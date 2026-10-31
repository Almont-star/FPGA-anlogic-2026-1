from pathlib import Path
R=Path(__file__).resolve().parents[1];F=R/'extracted/fpga2/firmware'
p=F/'pipeline.c';s=p.read_text().replace('#include "bface.h"','#include "bface.h"\n#include "l08_profile.h"')
a=s.index(' /* 384 -> 192');b=s.index(' if(bf_net(det',a)
s=s[:a]+''' uint32_t stamp=l08_tick();
 if(wire && L08_FUSED_PREPROCESS)l08_detector_input(wire,input);
 else l08_detector_reference(rgb,input);
 l08_pending[9]+=l08_tick()-stamp;stamp=l08_tick();
'''+s[b:]
s=s.replace('if(bf_net(det,arena,input,progress)){r->word[24]=10;return -1;}','int net_error=bf_net(det,arena,input,progress);\n l08_pending[10]=l08_tick()-stamp;stamp=l08_tick();\n if(net_error){r->word[24]=10;return -1;}')
s=s.replace('if(score<h->face_tau_q15)return 0;','if(score<h->face_tau_q15){l08_pending[11]=l08_tick()-stamp;return 0;}')
s=s.replace('if(flags){r->word[1]=BF_QUALITY;return 0;}','if(flags){l08_pending[11]=l08_tick()-stamp;r->word[1]=BF_QUALITY;return 0;}')
s=s.replace(' if(bf_net(id,arena,input,progress)){',' l08_pending[11]=l08_tick()-stamp;stamp=l08_tick();\n net_error=bf_net(id,arena,input,progress);l08_pending[12]=l08_tick()-stamp;stamp=l08_tick();\n if(net_error){')
s=s.replace(' int32_t scores[32];',' l08_pending[13]=l08_tick()-stamp;stamp=l08_tick();\n int32_t scores[32];')
s=s.replace(' return 0;\n}\nint bf_run_wire_verified',' l08_pending[14]=l08_tick()-stamp;\n return 0;\n}\nint bf_run_wire_verified')
p.write_text(s)
p=F/'main.c';s=p.read_text().replace('#include "bface.h"','#include "bface.h"\n#include "l08_profile.h"')
s=s.replace('uint64_t start=cycles();int inference_fault','l08_profile_begin(id);\n uint64_t start=cycles();uint32_t phase=(uint32_t)start;int inference_fault')
s=s.replace('if(bf_crc32(WIRE,43200)!=crc){','uint32_t actual_crc=bf_crc32(WIRE,43200);l08_pending[8]=l08_tick()-phase;\n  if(actual_crc!=crc){')
s=s.replace('   l06_letterbox(WIRE,FRAME);','   phase=l08_tick();\n   if(!L08_FUSED_PREPROCESS)l06_letterbox(WIRE,FRAME);\n   l08_pending[9]=l08_tick()-phase;')
s=s.replace('last_id=id;last_crc=crc;have_last=1;send_link();','last_id=id;last_crc=crc;have_last=1;phase=l08_tick();send_link();\n l08_profile_finish(out.state,elapsed,l08_tick()-phase);')
s=s.replace('if(model_ready&&(LINK(0)&1))','if(model_ready&&(LINK(0)&1)&&!(MMIO(UART_STATUS)&1))')
s=s.replace('  else if(cmd==10){','  else if(cmd==0x0b){\n   if(n)err=11;else{reply(cmd,0,seq,l08_last,sizeof(l08_last));continue;}\n  }\n  else if(cmd==10){')
p.write_text(s)
p=R/'ai_model/build_firmware.py';s=p.read_text().replace("a=ap.parse_args();zig=", "ap.add_argument('--fused-preprocess',action='store_true');a=ap.parse_args();zig=")
s=s.replace("'-Oz','-I'+str(FW)","'-Oz','-DL08_FUSED_PREPROCESS='+str(int(a.fused_preprocess)),'-I'+str(FW)")
s=s.replace("'l06_flash'];commands", "'l06_flash','l08_profile','l08_preprocess'];commands")
s=s.replace("'abi':5,", "'abi':5,'fused_preprocess':a.fused_preprocess,")
p.write_text(s)
p=R/'ai_model/build_native.py';s=p.read_text().replace("a=p.parse_args()", "p.add_argument('--fused-preprocess',action='store_true');a=p.parse_args()")
s=s.replace("FW/'kernels.c',", "FW/'l08_profile.c',FW/'l08_preprocess.c',FW/'kernels.c',")
s=s.replace("'-DL06_NATIVE_ORACLE=1',", "'-DL06_NATIVE_ORACLE=1','-DL08_FUSED_PREPROCESS='+str(int(a.fused_preprocess)),")
s=s.replace("ROOT/'ai_model/l06_native.dll'", "ROOT/('ai_model/l08_fused.dll' if a.fused_preprocess else 'ai_model/l06_native.dll')")
s=s.replace("ROOT/'ai_model/native_build.json'", "ROOT/('ai_model/native_fused_build.json' if a.fused_preprocess else 'ai_model/native_build.json')")
p.write_text(s)
# Existing stack audit validates linked jump targets, allow its new command range.
p=R/'ai_model/audit_stack.py';s=p.read_text().replace('count==10','count==11');p.write_text(s)
