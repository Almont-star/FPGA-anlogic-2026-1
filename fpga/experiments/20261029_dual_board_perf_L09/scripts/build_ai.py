"""Freeze and build the L06 AI project. No JTAG or board writes.
Routed timing/CDC gates run before bitgen. An emitted bit remains a board candidate.
"""
from pathlib import Path
import argparse,datetime,hashlib,json,re,shutil,subprocess,struct
ROOT=Path(__file__).resolve().parents[1]
AI=ROOT/'extracted/fpga2'; NAME='camera_to_dsi_display'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def write(p,text):p.parent.mkdir(parents=True,exist_ok=True);p.write_text(text,encoding='utf-8',newline='\n')
def main():
 ap=argparse.ArgumentParser(description=__doc__)
 ap.add_argument('--tag',required=True);ap.add_argument('--firmware',type=Path,required=True)
 ap.add_argument('--bram-kib',type=int,required=True,choices=[24,32,48])
 ap.add_argument('--td-home',type=Path,default=Path('C:/Users/35087/Desktop/FPGA-local-tools'))
 ap.add_argument('--prepare-only',action='store_true');ap.add_argument('--synthesis-only',action='store_true');ap.add_argument('--route-only',action='store_true')
 a=ap.parse_args();assert re.fullmatch(r'[A-Za-z0-9_-]+',a.tag)
 # Reject a capacity mismatch before freezing or spending time in TD.
 rtl=(AI/'fpga/rtl/bface_soc.v').read_text();capacity=int(re.search(r'parameter CNN_MAX_K=(\d+)',rtl)[1])
 model=ROOT/'ai_model/model.bfb';blob=model.read_bytes();head=struct.unpack_from('<32I',blob)
 maximum=0
 for start in [head[4],head[5]]:
  net=struct.unpack_from('<16I',blob,start)
  for i in range(net[1]):
   op=struct.unpack_from('<32I',blob,start+net[10]+i*128)
   if op[0]==1:
    tensor=struct.unpack_from('<8I',blob,start+net[9]+op[1]*32)
    maximum=max(maximum,op[4]*op[5]*(tensor[3]//op[10]))
 assert maximum<=capacity,f'real model requires k={maximum}; RTL supports only {capacity}'
 capacity_contract={'model_sha256':sha(model),'model_max_k':maximum,'rtl_max_k':capacity}
 fw=a.firmware.resolve();assert fw.is_file(),'compile the CURRENT firmware first'
 metadata=fw.with_name('build.json');assert metadata.is_file(),'production firmware build.json required'
 fwmeta=json.loads(metadata.read_text());assert fwmeta['firmware_hex_sha256']==sha(fw),'firmware manifest hash differs'
 assert fwmeta['bram_words']==a.bram_kib*256 and fwmeta['reserved_stack_bytes']>=8192,'BRAM/stack contract differs'
 assert fwmeta['firmware_bss_bytes']<a.bram_kib*1024-fwmeta['reserved_stack_bytes'],'firmware overlaps stack'
 for name,digest in fwmeta['sources'].items():
  assert sha(AI/'firmware'/name)==digest,'firmware source differs from compiled snapshot: '+name
 words=fw.read_text().split();assert len(words)==a.bram_kib*256,'hex capacity must match BRAM and firmware linker'
 assert all(re.fullmatch(r'[0-9a-fA-F]{8}',w) for w in words)
 build=ROOT/'builds'/('ai_'+a.tag);assert not build.exists(),'use a fresh build tag'
 snap=build/'inputs';snap.mkdir(parents=True)
 origin_sources={p.relative_to(AI).as_posix():sha(p) for folder in ['fpga','firmware','third_party'] for p in sorted((AI/folder).rglob('*')) if p.is_file() and not any(x=='__pycache__' for x in p.parts) and not p.match('*.vvp') and not p.match('*.log')}
 for folder in ['fpga','firmware','third_party']:
  shutil.copytree(AI/folder,snap/folder,ignore=shutil.ignore_patterns('__pycache__','*.vvp','*.log'))
 for name,digest in origin_sources.items():assert sha(snap/name)==digest,'input changed during copy: '+name
 frozen_fw=snap/'build/core/firmware.hex';frozen_fw.parent.mkdir(parents=True);shutil.copy2(fw,frozen_fw)
 # Retain the validated production manifest plus exact linked artifacts.
 for name in ['build.json','firmware_manifest.json','firmware.elf','firmware.map','firmware.bin','stack_usage.txt']:
  source=fw.with_name(name)
  if source.exists():shutil.copy2(source,frozen_fw.with_name(name))
 assert sha(frozen_fw)==fwmeta['firmware_hex_sha256'],'firmware changed while freezing'
 for name,digest in fwmeta['sources'].items():
  assert sha(snap/'firmware'/name)==digest,'source changed while freezing: '+name
 top=snap/'fpga/xt_vision/user_source/hdl_source/design_top_wrapper.v'
 txt=top.read_text();txt=re.sub(r'parameter FIRMWARE="[^"]+"',f'parameter FIRMWARE="{frozen_fw.as_posix()}"',txt)
 txt=re.sub(r'parameter BRAM_WORDS=\d+',f'parameter BRAM_WORDS={a.bram_kib*256}',txt);write(top,txt)
 pdir=snap/'fpga/xt_vision/td_project';project=pdir/(NAME+'.al');text=project.read_text()
 assert '<Device>PH1P35MDG324</Device>' in text and '<MODULE>design_top_wrapper</MODULE>' in text
 text=re.sub(r'(<Project[^>]* Path=")[^"]+',lambda m:m[1]+pdir.as_posix(),text)
 def source_path(m):
  resolved=(pdir/m[1]).resolve();assert resolved.is_relative_to(snap.resolve()) and resolved.exists(),str(resolved)
  return '<File Path="'+resolved.as_posix()+'"'
 text=re.sub(r'<File Path="([^"]+)"',source_path,text)
 write(project,text)
 pin=snap/'fpga/xt_vision/user_source/constraints_source/pin.adc'
 pins=dict(re.findall(r'set_pin_assignment\s+\{\s*(\S+)\s*\}\s*\{[^}]*LOCATION\s*=\s*(\S+?);',pin.read_text()))
 assert len(set(pins.values()))==len(pins),'duplicate physical package pins'
 expected={'I_sys_clk':'C4','I_rst_n':'R10','I_uart_rx':'J1','O_uart_tx':'H1','I_link_req':'R3','O_link_ack':'R2','O_link_return':'R1','O_flash_csn':'D14','I_flash_d1':'D16','O_flash_d2':'C16','O_flash_d3':'A13','O_flash_d0':'E13','O_flash_clk':'N6'}
 expected.update({f'I_link_data[{i}]':p for i,p in enumerate(['V2','V1','U2','U1','T4','T3','T2','R5'])})
 assert all(pins.get(k)==v for k,v in expected.items()),'physical link/flash/UART/reset map changed'
 sdc=pdir/(NAME+'.sdc');sdc_text=sdc.read_text();assert 'create_clock -name sys_clk_50m -period 20.000' in sdc_text
 assert not re.search(r'set_clock_groups|set_false_path\s+-from\s+\[all_',sdc_text),'broad CDC cuts forbidden'
 manifest={'created_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'scope':'AI_BUILD_NOT_BOARD_ACCEPTANCE','origin_sources':origin_sources,'bram_kib':a.bram_kib,'cnn_capacity':capacity_contract,'firmware_source':str(fw),'physical_pins':pins,'sources':{p.relative_to(snap).as_posix():sha(p) for p in sorted(snap.rglob('*')) if p.is_file()}}
 write(build/'input_manifest.json',json.dumps(manifest,indent=2))
 ddr=snap/'fpga/xt_vision/user_source/hdl_source/ph1p35_ddr/ddr2/src'
 common=f'''set ADCList {{"{pin.as_posix()}"}}
set IpADCList {{ ddr2 {ddr.as_posix()}/adc/ddr2.adc }}
set IpSDCList {{ ddr2 {ddr.as_posix()}/sdc/ddr2.sdc }}
set SDCList {{"{sdc.as_posix()}"}}
set area_option -packarea
set device_name ph1_35p.db
set package_name PH1P35MDG324
set prj_name {{{NAME}}}
set speed 3
set top_model_name {{design_top_wrapper}}
'''
 runs=['syn_1'] if a.synthesis_only else ['syn_1','phy_1']
 for step in runs:
  folder=build/step;folder.mkdir();write(folder/(NAME+'.prj'),text)
  settings=common+('set run_type syn\nset start_step read_design\nset end_step opt_gate\n' if step=='syn_1' else 'set run_type phy\nset start_step opt_place\nset end_step opt_route\nset parent ../syn_1\nset arr_filter false\nset drHoldFix on\nset phyWildParams {bitgen compress on}\n')
  write(folder/'settings.cfg',settings)
 print('Frozen AI inputs: '+str(build),flush=True)
 if a.prepare_only:return
 command=a.td_home/'bin/td_commands_prompt.exe';flow=a.td_home/'scripts/DefaultFlow.tcl'
 def run(folder,script,logname,marker=None):
  print('TD '+str(folder.name)+' '+logname,flush=True)
  with (folder/logname).open('w',encoding='utf-8') as log:p=subprocess.run([str(command),script.as_posix()],cwd=folder,stdout=log,stderr=subprocess.STDOUT)
  log=(folder/logname).read_text(errors='replace')
  assert p.returncode==0 and (marker is None or (folder/marker).exists()),'TD failed; '+str(folder/logname)
  assert not re.search(r'ERROR:|CRITICAL-WARNING:|No (?:clocks|nets|cells|regs|pins|ports) matched',log,re.I),'TD errors/unmatched constraints'
  return log
 for step in runs:
  folder=build/step;run(folder,flow,'console.log','.opt_gate.end.f' if step=='syn_1' else '.opt_route.end.f')
  if step=='syn_1':
   area=(folder/(NAME+'_gate.area')).read_text()
   for kind in ['dsp','eram',r'slice\*']:
    m=re.search(r'^#'+kind+r'\s+(\d+)\s+out of\s+(\d+)',area,re.M);assert m and int(m[1])<=int(m[2]),'resource overuse: '+kind
 if a.synthesis_only:return
 phy=build/'phy_1';timing=(phy/(NAME+'_pr.timing')).read_text()
 def number(pattern):
  m=re.search(pattern,timing);assert m,'missing STA field '+pattern;return float(m[1])
 cov=number(r'STA coverage\s*:\s*([\d.]+)%');setup=number(r'SWNS:\s*([\d.-]+)ns');hold=number(r'HWNS:\s*([\d.-]+)ns')
 assert cov>=95 and setup>=.100 and hold>=.020,'STA margin/coverage gate failed'
 assert number(r'STNS:\s*([\d.-]+)ns')==0 and number(r'HTNS:\s*([\d.-]+)ns')==0,'nonzero TNS'
 assert 'Both (Slow and Fast)' in timing and re.search(r'Slow\s*\|\s*yes\s+yes',timing) and re.search(r'Fast\s*\|\s*yes\s+yes',timing),'both corner max/min missing'
 endpoints=re.findall(r'(\d+)\s+Viol Endpoints',timing);assert endpoints and all(int(n)==0 for n in endpoints),'nonzero endpoint violations'
 check=(phy/(NAME+'_chk.timing')).read_text()
 for check_name in ['no clock','clock definition','invalid constraint','pll/clock buffer clock constraints','combinational loops']:
  assert re.search(r'checking '+re.escape(check_name)+r'\(0\)',check,re.I),'unresolved timing check '+check_name
 audit=build/'audit';audit.mkdir();db=phy/(NAME+'_pr.db')
 pairs={'REQ':['bridge/req_sync1','bridge/req_sync2'],'ACK':['bridge/ack_sync1','bridge/ack_sync2'],'HOST_UART':['soc/uart/rx1','soc/uart/rx2'],'CALIB':['calib_pipe[0]','calib_pipe[1]'],'GPIO_REQ':['link/byte_rx/req_meta','link/byte_rx/req_sync']}
 pairs.update({f'GPIO_DATA{i}':[f'link/byte_rx/data_meta[{i}]',f'link/byte_rx/data_sync[{i}]'] for i in range(8)})
 tcl=f'import_device ph1_35p.db -package PH1P35MDG324 -speed 3\nimport_db {{{db.as_posix()}}}\nupdate_timing\n'
 for label,(first,second) in pairs.items():
  tcl+=f'puts "COUNT_{label}_1=[llength [get_regs {{{first}}}]]"\nputs "COUNT_{label}_2=[llength [get_regs {{{second}}}]]"\nreport_timing_path -from [get_regs {{{first}}}] -to [get_regs {{{second}}}] -file {{{(audit/(label+".timing")).as_posix()}}}\n'
 tcl+=f'report_timing_ignored -file {{{(audit/"ignored.timing").as_posix()}}}\nreport_clock_intersection -file {{{(audit/"clock_intersection.timing").as_posix()}}}\ncheck_timing -verbose -file {{{(audit/"check.timing").as_posix()}}}\nexit\n'
 write(audit/'audit.tcl',tcl);log=run(audit,audit/'audit.tcl','console.log')
 for label in pairs:
  for n in [1,2]:assert re.search('COUNT_'+label+'_'+str(n)+r'=1\b',log),'CDC register missing or nonunique '+label
  assert (audit/(label+'.timing')).exists(),'CDC path report missing'
 signoff={'passed':True,'setup_ns':setup,'hold_ns':hold,'coverage_percent':cov,'TNS_ns':0,'violation_endpoints':0,'corners':['Slow','Fast'],'CDC':'explicit first and second stages present; see audit reports','board_accepted':False}
 write(build/'sta_signoff.json',json.dumps(signoff,indent=2))
 if a.route_only:return
 cfg=phy/'settings.cfg';write(cfg,cfg.read_text().replace('set start_step opt_place','set start_step bitgen').replace('set end_step opt_route','set end_step bitgen'))
 run(phy,flow,'bitgen_console.log','.bitgen.end.f');bit=phy/(NAME+'.bit');assert bit.is_file()
 signoff.update(bit_sha256=sha(bit),bit=str(bit));write(build/'sta_signoff.json',json.dumps(signoff,indent=2))
 print('AI bit generated, pending full offline + board acceptance: '+str(bit),flush=True)
if __name__=='__main__':main()