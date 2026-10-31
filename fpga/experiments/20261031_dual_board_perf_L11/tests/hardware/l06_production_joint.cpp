#include "Vl06_joint_top.h"
#include "verilated.h"
#include <vector>
#include <string>
#include <fstream>
#include <iostream>
#include <memory>
#include <stdexcept>
#include <cstring>
#include <chrono>
#include <iomanip>
#include <algorithm>
using Bytes=std::vector<uint8_t>;
static uint64_t cycles=0,reads=0,writes=0,starts=0; double sc_time_stamp(){return double(cycles)*20;}
static uint32_t detector_input_crc=0,identity_input_crc=0;
static std::unique_ptr<Vl06_joint_top> d; static Bytes mem(64*1024*1024),host_rx,link_rx;
static uint32_t oldprogress=~0u;
static void check(bool b,const std::string&s){if(!b)throw std::runtime_error(s);}
static Bytes file(const std::string&s){std::ifstream f(s,std::ios::binary);check(bool(f),"open "+s);return Bytes(std::istreambuf_iterator<char>(f),{});}
static uint32_t u32(const uint8_t*p){return uint32_t(p[0])|(uint32_t(p[1])<<8)|(uint32_t(p[2])<<16)|(uint32_t(p[3])<<24);}
static void p32(Bytes&b,uint32_t v){for(int i=0;i<4;i++)b.push_back(v>>(8*i));}
static uint32_t crc32(const uint8_t*p,size_t n){uint32_t c=~0u;for(size_t i=0;i<n;i++){c^=p[i];for(int k=0;k<8;k++)c=(c>>1)^(0xedb88320u&uint32_t(-int32_t(c&1)));}return ~c;}
static uint16_t crc16(const uint8_t*p,size_t n){uint16_t c=65535;for(size_t i=0;i<n;i++){c^=uint16_t(p[i])<<8;for(int j=0;j<8;j++)c=(c<<1)^((c&32768)?0x1021:0);}return c;}
struct Serial {bool prev=true;int bit=-1,wait=0,div;uint8_t shift=0;Bytes*output;Serial(int n,Bytes*b):div(n),output(b){}
 void tick(bool tx){if(bit<0){if(prev&&!tx){bit=0;wait=div+div/2;shift=0;}}else if(!--wait){if(bit<8){shift|=uint8_t(tx)<<bit;bit++;wait=div;}else{check(tx,"UART stop");output->push_back(shift);bit=-1;}}prev=tx;}};
static Serial hs(54,&host_rx),ls(434,&link_rx);
static void tick(){d->clk=0;d->eval();bool req=d->line_req,wr=d->line_write;uint32_t a=d->line_addr,w[4];std::memcpy(w,&d->line_wdata[0],16);d->line_done=0;
 if(req){check(!(a&15)&&a+16<=mem.size(),"DDR address");if(wr){std::memcpy(mem.data()+a,w,16);writes++;}else{std::memcpy(&d->line_rdata[0],mem.data()+a,16);reads++;}d->line_done=1;}
 d->clk=1;d->eval();cycles++; hs.tick(d->uart_tx);ls.tick(d->link_return);
 check(!d->trap&&!d->fault,"CPU fault pc="+std::to_string(d->pc)+" progress="+std::to_string(d->progress));
 if(d->cnn_start){
  starts++;
  uint32_t det=u32(mem.data()+16);
  if(starts==1||starts==uint64_t(u32(mem.data()+det+4))+1){
   uint32_t net=u32(mem.data()+(starts==1?16:20));
   uint32_t tensor=net+u32(mem.data()+net+36)+32*u32(mem.data()+net+12);
   check(tensor+32<=mem.size(),"input tensor bounds");
   uint32_t offset=0x1000000u+u32(mem.data()+tensor);
   uint64_t count=uint64_t(u32(mem.data()+tensor+4))*u32(mem.data()+tensor+8)*u32(mem.data()+tensor+12);
   check(offset+count<=mem.size(),"input arena bounds");
   uint32_t crc=crc32(mem.data()+offset,size_t(count));
   if(starts==1)detector_input_crc=crc;else identity_input_crc=crc;
   std::cout<<"L09_INPUT_CRC "<<(starts==1?"detector":"identity")<<" "<<crc<<" bytes="<<count<<std::endl;
  }
 }
 if(d->progress!=oldprogress){oldprogress=d->progress;std::cout<<"PROGRESS "<<std::hex<<oldprogress<<std::dec<<" cycles="<<cycles<<" starts="<<starts<<std::endl;}
 if(cycles%100000000==0)std::cout<<"TICK "<<cycles<<" reads="<<reads<<" writes="<<writes<<" starts="<<starts<<std::endl;
}
static void spin(uint64_t n){for(uint64_t i=0;i<n;i++)tick();}
static void byte(uint8_t b){d->uart_rx=0;spin(54);for(int i=0;i<8;i++){d->uart_rx=(b>>i)&1;spin(54);}d->uart_rx=1;spin(54);}
static Bytes command(int cmd,int seq,const Bytes&p,uint64_t budget,int expected_error=0){check(host_rx.empty(),"old host response");Bytes b={'B','F','P','1',uint8_t(cmd),0,uint8_t(seq),uint8_t(seq>>8)};p32(b,uint32_t(p.size()));b.insert(b.end(),p.begin(),p.end());p32(b,crc32(b.data(),b.size()));uint64_t t=cycles;for(uint8_t x:b)byte(x);
 size_t size=0;while(true){tick();check(cycles-t<budget,"host command timeout "+std::to_string(cmd));if(host_rx.size()>=12&&!size){check(!std::memcmp(host_rx.data(),"BFP1",4),"host magic");size=16+u32(host_rx.data()+8);check(size<=1040,"host length");}if(size&&host_rx.size()>=size)break;}
 if(host_rx[5]){std::cerr<<"HOST ERROR bytes=";for(auto z:host_rx)std::cerr<<std::hex<<int(z)<<",";std::cerr<<std::dec<<std::endl;}
 check(host_rx[4]==(cmd|128)&&host_rx[5]==expected_error&&host_rx[6]==seq&&host_rx[7]==seq>>8,"host command error "+std::to_string(cmd));check(u32(host_rx.data()+size-4)==crc32(host_rx.data(),size-4),"host CRC");Bytes reply(host_rx.begin()+12,host_rx.end()-4);host_rx.clear();std::cout<<"COMMAND PASS "<<cmd<<" cycles="<<cycles-t<<std::endl;return reply;
}
static void gpio(uint8_t b){d->link_data=b;spin(4);d->link_req=1;int wait=0;while(!d->link_ack){tick();check(++wait<1000,"GPIO ACK high timeout");}d->link_req=0;wait=0;while(d->link_ack){tick();check(++wait<1000,"GPIO ACK low timeout");}spin(5);}
static Bytes await_result(uint32_t fid,uint64_t budget){size_t consumed=0;int acks=0;uint64_t begin=cycles;while(true){tick();check(cycles-begin<budget,"response deadline");while(link_rx.size()>=consumed+4){auto*q=link_rx.data()+consumed;if(q[0]!=0xd3){consumed++;continue;}size_t n=q[1]==0x91?16:q[1]==0xa4?40:0;if(!n){consumed++;continue;}if(link_rx.size()<consumed+n)break;check(crc16(q+2,n-4)==uint16_t(q[n-2]*256+q[n-1]),"response CRC");if(n==16){check(u32(q+4)==fid,"replay ACK frame");acks++;}else if(q[7]==1){check(acks==1&&u32(q+8)==fid,"replay result frame/ACK");return Bytes(q,q+40);}consumed+=n;}}}
static Bytes frame_packet(const Bytes&rgb,uint32_t fid){Bytes h={0xd9,0xa6,0xc3,0x5a,2,32,1,0};p32(h,fid);uint16_t dims[8]={1280,720,160,90,0,0,1280,720};for(auto x:dims){h.push_back(x);h.push_back(x>>8);}p32(h,43200);Bytes out=h;for(size_t off=0,j=0;off<rgb.size();off+=512,j++){Bytes b;uint16_t n=uint16_t(std::min(size_t(512),rgb.size()-off));b.push_back(j);b.push_back(j>>8);b.push_back(n);b.push_back(n>>8);b.insert(b.end(),rgb.begin()+off,rgb.begin()+off+n);uint16_t c=crc16(b.data(),b.size());out.insert(out.end(),b.begin(),b.end());out.push_back(c>>8);out.push_back(c);}Bytes c(h.begin()+4,h.end());c.insert(c.end(),rgb.begin(),rgb.end());p32(out,crc32(c.data(),c.size()));return out;}
int main(int argc,char**argv){try{check(argc==5,"usage model.bfb frame.rgb expected.packet output.json");auto begin=std::chrono::steady_clock::now();Bytes model=file(argv[1]),rgb=file(argv[2]),expected=file(argv[3]);check(rgb.size()==43200&&expected.size()==40,"input sizes");std::memcpy(mem.data(),model.data(),model.size());
 d.reset(new Vl06_joint_top);d->resetn=0;d->uart_rx=1;d->link_req=0;d->link_data=0;d->miso=1;d->line_done=0;spin(16);d->resetn=1;spin(10000);
 auto ping=command(1,1,{},1000000);check(ping.size()==32&&u32(ping.data())==5&&u32(ping.data()+8)==0,"failed flash boot must keep model disabled");Bytes p;p32(p,uint32_t(model.size()));command(3,2,p,1000000000);check(d->receive_enabled,"model valid but RX disabled");
 // Wire image v2: real GPIO handshake, per-chunk CRC and whole-frame CRC.
 Bytes packet=frame_packet(rgb,0x12345678);link_rx.clear();for(auto b:packet)gpio(b);uint64_t start=cycles;size_t consumed=0;Bytes result;int acks=0;
 while(result.empty()){tick();check(cycles-start<1505000000ull,"full production inference deadline");while(link_rx.size()>=consumed+4){auto*q=link_rx.data()+consumed;if(q[0]!=0xd3){consumed++;continue;}size_t n=q[1]==0x91?16:q[1]==0xa4?40:0;if(!n){consumed++;continue;}if(link_rx.size()<consumed+n)break;if(n==16){check(u32(q+4)==0x12345678,"ACK frame");acks++;}else if(q[7]==1){result.assign(q,q+40);}consumed+=n;}}
 check(acks==1&&starts>50,"not real GPIO + CNN pipeline");check(crc16(result.data()+2,36)==uint16_t(result[38]*256+result[39]),"result CRC");
 for(size_t i=0;i<38;i++)if(!(i>=28&&i<32))check(result[i]==expected[i],"native vs RV32 RTL result byte "+std::to_string(i)+" expected="+std::to_string(expected[i])+" got="+std::to_string(result[i]));
 uint64_t inference_cycles=cycles-start,first_starts=starts;
 spin(20000);Bytes perf=command(0x0b,50,{},1000000);
 check(perf.size()==80&&u32(perf.data())==0x3146504c&&u32(perf.data()+4)==1&&u32(perf.data()+8)==80,"L08 profile header");
 check((u32(perf.data()+12)&1)&&u32(perf.data()+16)==0x12345678&&u32(perf.data()+28)==1,"L08 profile complete/frame/generation");
 check((u32(perf.data()+12)&4)!=0,"L09 selected fused firmware reported fused=false");
 check(u32(perf.data()+32)>0&&u32(perf.data()+36)>0&&u32(perf.data()+40)>0&&u32(perf.data()+48)>0&&u32(perf.data()+60)>0,"L08 profile stages");
 std::ofstream pf(std::string(argv[4])+".profile.bin",std::ios::binary);pf.write(reinterpret_cast<const char*>(perf.data()),perf.size());pf.close();
 Bytes network=command(0x0c,54,{},1000000);
 check(network.size()==164&&std::equal(perf.begin(),perf.end(),network.begin())&&u32(network.data()+160)==1,"network profile atomic LPF1 prefix/version");
 uint64_t network_reads=0,network_writes=0;
 for(unsigned which=0;which<2;which++){
  const auto*p=network.data()+80+40*which;
  uint32_t net=u32(model.data()+16+4*which),nops=u32(model.data()+net+4),tensors=u32(model.data()+net+36),ops=u32(model.data()+net+40);
  uint64_t macs=0;
  for(uint32_t j=0;j<nops;j++){
   const auto*o=model.data()+net+ops+128*j;if(u32(o)!=1)continue;
   const auto*a=model.data()+net+tensors+32*u32(o+4);const auto*z=model.data()+net+tensors+32*u32(o+12);
   macs+=uint64_t(u32(z+4))*u32(z+8)*u32(z+12)*u32(o+16)*u32(o+20)*(u32(a+12)/u32(o+40));
  }
  check(macs<=0xffffffffu&&u32(p+24)==macs,"hardware useful MAC count matches model");
  check(u32(p+36)==nops&&u32(p+8)>0&&u32(p+12)>0&&u32(p+20)>0,"network CPU/engine/ops counters");
  uint64_t software=0;for(unsigned j=0;j<5;j++)software+=u32(p+4*j);
  check(software<=u32(perf.data()+(which?48:40)),"network software segments bounded by LPF1 interval");
  network_reads+=u32(p+28);network_writes+=u32(p+32);
 }
 check(network_reads>0&&network_reads<=reads&&network_writes>0&&network_writes<=writes,"network cumulative line counters use deltas");
 check(starts==first_starts,"read-only network profile must not launch CNN");
 std::ofstream np(std::string(argv[4])+".network.bin",std::ios::binary);np.write(reinterpret_cast<const char*>(network.data()),network.size());np.close();
 std::cout<<"L11 NETWORK PROFILE PASS"<<std::endl;
 spin(20000);link_rx.clear();for(auto b:packet)gpio(b);Bytes replay=await_result(0x12345678,1000000);check(replay==result&&starts==first_starts,"duplicate frame must replay exact result without CNN");std::cout<<"REPLAY PASS starts="<<starts<<std::endl;
 spin(20000);Bytes different=rgb;different[0]^=1;Bytes conflict_packet=frame_packet(different,0x12345678);link_rx.clear();for(auto b:conflict_packet)gpio(b);Bytes conflict=await_result(0x12345678,1000000);check(conflict[4]==5&&conflict[5]==0&&starts==first_starts,"same frame id different CRC must reject without CNN");check(u32(conflict.data()+32)==crc32(different.data(),different.size()),"conflict binds received pixel CRC");std::cout<<"CONFLICT PASS"<<std::endl;
 spin(20000);Bytes same=command(0x0b,51,{},1000000);check(same==perf,"duplicate/conflict must not refresh profile");
 check(command(0x0c,55,{},1000000)==network,"duplicate/conflict must not refresh network profile");
 Bytes invalid_query={1};command(0x0b,52,invalid_query,1000000,1);command(0x0c,56,invalid_query,1000000,1);
 std::cout<<"L08 READONLY PROFILE PASS"<<std::endl;
 spin(20000);ping=command(1,3,{},1000000);check(u32(ping.data()+12)==0,"GPIO image cannot remain host-ready");Bytes diagnostic=command(5,4,{},1000000);check(diagnostic.size()==128&&u32(diagnostic.data()+4)==4&&u32(diagnostic.data()+96)==20&&starts==first_starts,"host stale image must not run CNN");
 d->resetn=0;spin(16);host_rx.clear();link_rx.clear();hs=Serial(54,&host_rx);ls=Serial(434,&link_rx);d->resetn=1;spin(10000);Bytes empty=command(0x0b,53,{},1000000);check(empty==Bytes(80,0),"reset clears profile");ping=command(1,5,{},1000000);check(u32(ping.data()+8)==0&&u32(ping.data()+12)==0,"reset with absent flash must disable model and image");check(!d->receive_enabled,"reset must not accept frames without valid model");std::cout<<"RESET ABSENT FLASH PASS"<<std::endl;
 Bytes cleared=command(0x0c,57,{},1000000);check(cleared.size()==164&&u32(cleared.data()+160)==1&&std::all_of(cleared.begin(),cleared.begin()+160,[](uint8_t b){return b==0;}),"reset clears network profile");
 mem[64]^=1;command(3,6,p,1000000000,1);ping=command(1,7,{},1000000);check(u32(ping.data()+8)==0&&!d->receive_enabled,"corrupted model must remain disabled");std::cout<<"CORRUPT MODEL PASS"<<std::endl;
 std::ofstream o(argv[4]);o<<"{\n\"passed\":true,\n\"scope\":\"PRODUCTION_MAIN_REAL_GPIO_CNN_CACHE_ARBITER_BEHAVIORAL_DDR\",\n\"flash_boot\":\"absent JEDEC fails closed; model preloaded DDR then actual host COMMIT validates\",\n\"cycles\":"<<cycles<<",\n\"inference_cycles\":"<<inference_cycles<<",\n\"replay_duplicate_pass\":true,\n\"same_id_crc_conflict_pass\":true,\n\"stale_host_image_pass\":true,\n\"reset_absent_flash_pass\":true,\n\"corrupted_model_pass\":true,\n\"cnn_starts\":"<<starts<<",\n\"ddr_reads\":"<<reads<<",\n\"ddr_writes\":"<<writes<<",\n\"result_hex\":\"";for(auto b:result)o<<std::hex<<std::setfill('0')<<std::setw(2)<<int(b);o<<"\",\n\"seconds\":"<<std::dec<<std::chrono::duration<double>(std::chrono::steady_clock::now()-begin).count()<<"\n}\n";std::cout<<"L06_PRODUCTION_JOINT_PASS cycles="<<cycles<<" starts="<<starts<<std::endl;d.reset();return 0;
 }catch(const std::exception&e){std::cerr<<"FAIL "<<e.what()<<" cycles="<<cycles<<std::endl;d.reset();return 1;}}
