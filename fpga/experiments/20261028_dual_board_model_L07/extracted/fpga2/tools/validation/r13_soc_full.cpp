/* Independent ACTUAL RV32 firmware + cache + arbiter + CNN RTL simulation.
 * DDR preloaded before reset release; line backend behavioral. No physical DDR,
 * CDC bridge, full UART upload or board. No C neural-network implementation.
 */
#ifdef BF_WITH_BRIDGE
#include "Vbface_soc_bridge.h"
#include "Vbface_soc_bridge___024root.h"
using Top=Vbface_soc_bridge;
#define BF_BRAM (dut->rootp->bface_soc_bridge__DOT__soc__DOT__bram)
#else
#include "Vbface_soc.h"
#include "Vbface_soc___024root.h"
using Top=Vbface_soc;
#define BF_BRAM (dut->rootp->bface_soc__DOT__bram)
#endif
#include "verilated.h"
#include <vector>
#include <string>
#include <fstream>
#include <iostream>
#include <memory>
#include <stdexcept>
#include <cstring>
#include <chrono>
using Bytes=std::vector<uint8_t>;
#ifndef BF_BRAM_WORDS
#define BF_BRAM_WORDS 8192
#endif
static constexpr int bram_words=BF_BRAM_WORDS, stack_floor=bram_words-2048;
static uint64_t cycles=0,reads=0,writes=0;
double sc_time_stamp(){return double(cycles)*20.0;}
static std::unique_ptr<Top> dut;
static Bytes mem(64*1024*1024,0xa5),rx;
static bool pending=false,pwr=false,prev_tx=true;
static uint32_t pa,pdata[4],random_state=0x75ab1234;
static int wait_left=0,rx_wait=0,rx_bit=-1;static uint8_t rx_shift=0;
static void check(bool b,const std::string&s){if(!b)throw std::runtime_error(s);}
static Bytes file(const std::string &s){std::ifstream f(s,std::ios::binary);check(bool(f),"open "+s);return Bytes(std::istreambuf_iterator<char>(f),{});}
static uint32_t u32(const uint8_t*p){return uint32_t(p[0])|(uint32_t(p[1])<<8)|(uint32_t(p[2])<<16)|(uint32_t(p[3])<<24);}
static void p32(Bytes&b,uint32_t v){for(int i=0;i<4;i++)b.push_back(uint8_t(v>>(8*i)));}
static uint32_t crc32(const uint8_t*p,size_t n){uint32_t c=~0u;for(size_t i=0;i<n;i++){c^=p[i];for(int k=0;k<8;k++)c=(c>>1)^(0xedb88320u&uint32_t(-int32_t(c&1)));}return ~c;}
#ifndef BF_WITH_BRIDGE
static void tick(){
 dut->clk=0;dut->eval();bool req=dut->line_req;uint32_t a=dut->line_addr;bool wr=dut->line_write;uint32_t w[4];std::memcpy(w,&dut->line_wdata[0],16);
 dut->line_done=0;dut->line_error=0;
 if(pending){if(wait_left>0)--wait_left;else{if(pwr)std::memcpy(mem.data()+pa,pdata,16);else std::memcpy(&dut->line_rdata[0],mem.data()+pa,16);dut->line_done=1;pending=false;}}
 if(req){check(!pending,"overlapping line requests");check(!(a&15)&&a<=mem.size()-16,"bad DDR address");pa=a;pwr=wr;std::memcpy(pdata,w,16);pending=true;random_state^=random_state<<13;random_state^=random_state>>17;random_state^=random_state<<5;wait_left=1+(random_state&7);if(wr)++writes;else ++reads;}
 dut->clk=1;dut->eval();++cycles;
 check(!dut->trap&&!dut->fault,"SoC trap/fault, progress="+std::to_string(dut->progress));
 bool tx=dut->uart_tx;
 if(rx_bit<0){if(prev_tx&&!tx){rx_bit=0;rx_wait=81;rx_shift=0;}}
 else if(--rx_wait==0){if(rx_bit<8){rx_shift|=(uint8_t(tx)<<rx_bit);++rx_bit;rx_wait=54;}else{check(tx,"UART bad stop");rx.push_back(rx_shift);rx_bit=-1;}}
 prev_tx=tx;
 if(cycles%100000000==0)std::cout<<"PROGRESS cycles="<<cycles<<" layer="<<dut->progress<<" reads="<<reads<<" writes="<<writes<<std::endl;
}
#else
#include "r14_bridge_backend.hpp"
#endif
static void spin(int n){for(int i=0;i<n;i++)tick();}
static void byte(uint8_t b){dut->uart_rx=0;spin(54);for(int i=0;i<8;i++){dut->uart_rx=(b>>i)&1;spin(54);}dut->uart_rx=1;spin(54);}
static Bytes command(int cmd,int seq,const Bytes &payload,uint64_t max_cycles,int expected_error=0){
 check(rx.empty(),"unconsumed UART response");Bytes b={'B','F','P','1',uint8_t(cmd),0,uint8_t(seq),uint8_t(seq>>8)};p32(b,uint32_t(payload.size()));b.insert(b.end(),payload.begin(),payload.end());p32(b,crc32(b.data(),b.size()));
 uint64_t start=cycles;for(uint8_t v:b)byte(v);
 size_t length=0;while(true){tick();check(cycles-start<max_cycles,"command timeout "+std::to_string(cmd));
  if(rx.size()>=12&&!length){check(std::string((char*)rx.data(),4)=="BFP1","UART magic");length=16+u32(rx.data()+8);check(length<=1040,"UART response length");}
  if(length&&rx.size()>=length)break;
 }
 check(rx.size()==length&&rx[4]==(cmd|128)&&rx[5]==expected_error&&rx[6]==seq&&rx[7]==(seq>>8),"command error "+std::to_string(cmd)+" error="+std::to_string(rx.size()>=16?u32(rx.data()+12):0));
 check(u32(rx.data()+length-4)==crc32(rx.data(),length-4),"UART CRC");Bytes response(rx.begin()+12,rx.end()-4);rx.clear();
 std::cout<<"COMMAND PASS cmd="<<cmd<<" cycles="<<cycles-start<<" bytes="<<response.size()<<std::endl;return response;
}
int main(int argc,char**argv){
 try{
  check(argc==5||argc==6,"usage model.bfb rgb.bin expected.words output.json [upload_rgb]");auto start=std::chrono::steady_clock::now();
#if BF_FIXED_ONLY
  constexpr int frame=112,abi=3;
#else
  constexpr int frame=384,abi=2;
#endif
  Bytes model=file(argv[1]),rgb=file(argv[2]),expected=file(argv[3]);check(rgb.size()==frame*frame*3&&expected.size()==128,"input size");
  std::memcpy(mem.data(),model.data(),model.size());
  if(argc==6)std::memset(mem.data()+0x00800000,0,rgb.size()); /* UART must actually populate RGB. */
  else std::memcpy(mem.data()+0x00800000,rgb.data(),rgb.size());
  dut.reset(new Top);dut->resetn=0;dut->uart_rx=1;dut->ddr_ready=1;dut->ddr_error=0;
#ifdef BF_WITH_BRIDGE
  dut->dclk=0;dut->awready=0;dut->wready=0;dut->arready=0;dut->drvalid=0;for(int k=0;k<4;k++)dut->drdata[k]=0;
#else
  dut->line_done=0;dut->line_error=0;for(int k=0;k<4;k++)dut->line_rdata[k]=0;
#endif
  spin(16);
  for(int i=stack_floor;i<bram_words;i++)BF_BRAM[i]=0xa5c35a3c;
  dut->resetn=1;spin(4000);auto ping=command(1,1,{},1000000);check(ping.size()==32&&u32(ping.data())==abi&&(u32(ping.data()+4)&3)==1,"boot PING");
#if BF_FIXED_ONLY
  auto profile=command(10,7,{},1000000);uint32_t pw[8]={0x31524f46,1,112,112,3,37632,3,1};check(profile.size()==32&&!std::memcmp(profile.data(),pw,32),"fixed profile");
#endif
  Bytes p;
#if BF_FIXED_ONLY
  // Actual package bytes are ABI3. A bad complete CRC must clear model_ready.
  p32(p,uint32_t(model.size()-1));auto bad_model=command(3,12,p,1500000000ull,1);check(u32(bad_model.data())==202,"bad model accepted");
  ping=command(1,13,{},1000000);check(!u32(ping.data()+8),"failed model commit kept ready");
#endif
  p.clear();p32(p,uint32_t(model.size()));command(3,2,p,1500000000ull);
#if BF_FIXED_ONLY
  // Bounds, bad COMMIT invalidation, and fail-closed RUN through actual UART.
  p.clear();p32(p,uint32_t(rgb.size()));p.push_back(0x12);auto er=command(4,8,p,1000000,1);check(u32(er.data())==6,"image bound not rejected");
  p.clear();p32(p,crc32(mem.data()+0x00800000,rgb.size())^1);er=command(9,9,p,1000000000ull,1);check(u32(er.data())==7,"bad image CRC accepted");
  auto fail=command(5,10,{},1000000);check(u32(fail.data()+4)==4&&u32(fail.data()+8)==0xffffffff,"failed commit silently no warning");
  if(argc==6){
   for(size_t off=0;off<rgb.size();off+=1000){p.clear();p32(p,uint32_t(off));size_t end=std::min(off+1000,rgb.size());p.insert(p.end(),rgb.begin()+off,rgb.begin()+end);command(4,11,p,10000000);}
  }
#endif
  p.clear();p32(p,crc32(rgb.data(),rgb.size()));command(9,3,p,1000000000ull);
  uint64_t r0=reads,w0=writes,c0=cycles;auto result=command(5,4,{},3500000000ull);
  check(result.size()==128,"RUN payload");for(int i=0;i<32;i++)if(i!=21&&i!=22)check(u32(result.data()+i*4)==u32(expected.data()+i*4),"result mismatch word "+std::to_string(i));
  uint64_t run_cycles=u32(result.data()+21*4)|(uint64_t(u32(result.data()+22*4))<<32),run_reads=reads-r0,run_writes=writes-w0,run_roundtrip=cycles-c0;
  auto stats=command(8,5,{},1000000);check(stats.size()==32&&u32(stats.data())==0x42464131,"missing hardware CNN engine");
  if(u32(result.data()+4)!=3)check(u32(stats.data()+5*4)>0&&run_reads&&run_writes,"missing hardware MAC activity");
  ping=command(1,6,{},1000000);check((u32(ping.data()+4)&3)==1&&u32(ping.data()+8)==1&&u32(ping.data()+12)==1,"health check");
  check(BF_BRAM[stack_floor]==0xa5c35a3c,"stack overflow guard");int low=bram_words;for(int i=stack_floor;i<bram_words;i++)if(BF_BRAM[i]!=0xa5c35a3c){low=i;break;}
  std::ofstream out(argv[4]);out<<"{\n  \"passed\":true,\n  \"scope\":\"ACTUAL_RV32_CACHE_ARBITER_ALL_CNN_RTL_PRELOADED_NOT_PHY_FULL_UART_UPLOAD_OR_BOARD\",\n";
#ifdef BF_WITH_BRIDGE
  out<<"  \"real_cdc_bridge\":true,\n  \"cpu_period_ps\":20000,\n  \"ddr_period_ps\":7500,\n  \"independent_aw_w_ar_backpressure\":true,\n";
#else
  out<<"  \"real_cdc_bridge\":false,\n";
#endif
  out<<"  \"full_rgb_uart_upload\":"<<(argc==6?"true":"false")<<",\n";
  out<<"  \"run_cycles\":"<<run_cycles<<",\n  \"run_roundtrip_cycles\":"<<run_roundtrip<<",\n  \"run_read_lines\":"<<run_reads<<",\n  \"run_write_lines\":"<<run_writes<<",\n  \"bram_bytes\":"<<bram_words*4<<",\n  \"stack_watermark_bytes_this_case_only\":"<<(bram_words-low)*4<<",\n  \"result_words\":[";for(int i=0;i<32;i++)out<<(i?",":"")<<u32(result.data()+i*4);out<<"]\n}\n";out.close();
  dut->final();dut.reset();std::cout<<"FULL_SOC_RTL_PASS NOT_BOARD cycles="<<cycles<<" wall_seconds="<<std::chrono::duration<double>(std::chrono::steady_clock::now()-start).count()<<std::endl;return 0;
 }catch(const std::exception&e){dut.reset();std::cerr<<"FAIL "<<e.what()<<std::endl;return 1;}
}
