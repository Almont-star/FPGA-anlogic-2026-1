from pathlib import Path
import shutil
R=Path.cwd();p=R/'video/rtl/image_frame_tx.v';s=p.read_text().replace('    // 50 MHz','    wire failed;\n    // 50 MHz').replace('    wire failed=','    assign failed=');p.write_text(s)
B=R.parent/'20261028_dual_board_model_L07'
shutil.copytree(B/'extracted/fpga2/tools',R/'extracted/fpga2/tools',dirs_exist_ok=True,ignore=shutil.ignore_patterns('__pycache__','*.dll','*.exe'))
for folder in ('firmware','deploy'):
 shutil.copytree(B/'incoming/fpga2'/folder,R/'incoming/fpga2'/folder,dirs_exist_ok=True,ignore=shutil.ignore_patterns('__pycache__','*.elf','*.bit','*.dll','*.exe'))
p=R/'tests/hardware/l06_production_joint.cpp';s=p.read_text();s=s.replace(' spin(20000);link_rx.clear();for(auto b:packet)', ''' spin(20000);Bytes perf=command(0x0b,50,{},1000000);
 check(perf.size()==80&&u32(perf.data())==0x3146504c&&u32(perf.data()+4)==1&&u32(perf.data()+8)==80,"L08 profile header");
 check((u32(perf.data()+12)&1)&&u32(perf.data()+16)==0x12345678&&u32(perf.data()+28)==1,"L08 profile complete/frame/generation");
 check(u32(perf.data()+32)>0&&u32(perf.data()+36)>0&&u32(perf.data()+40)>0&&u32(perf.data()+48)>0&&u32(perf.data()+60)>0,"L08 profile stages");
 std::ofstream pf(std::string(argv[4])+".profile.bin",std::ios::binary);pf.write(reinterpret_cast<const char*>(perf.data()),perf.size());pf.close();
 spin(20000);link_rx.clear();for(auto b:packet)''')
s=s.replace('std::cout<<"CONFLICT PASS"<<std::endl;', '''std::cout<<"CONFLICT PASS"<<std::endl;
 spin(20000);Bytes same=command(0x0b,51,{},1000000);check(same==perf,"duplicate/conflict must not refresh profile");
 Bytes invalid_query={1};command(0x0b,52,invalid_query,1000000,1);
 std::cout<<"L08 READONLY PROFILE PASS"<<std::endl;''')
s=s.replace('spin(10000);ping=command(1,5,{},1000000);','spin(10000);Bytes empty=command(0x0b,53,{},1000000);check(empty==Bytes(80,0),"reset clears profile");ping=command(1,5,{},1000000);')
p.write_text(s)
