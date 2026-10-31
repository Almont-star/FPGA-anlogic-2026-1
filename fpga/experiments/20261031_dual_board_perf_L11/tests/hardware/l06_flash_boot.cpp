// Production RV32 boot with a read-only, pin-level mode-0 SPI Flash model.
#include "Vl06_joint_top.h"
#include "verilated.h"
#include <algorithm>
#include <cstdint>
#include <cstring>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <memory>
#include <stdexcept>
#include <string>
#include <vector>
using Bytes = std::vector<uint8_t>;
static uint64_t cycles=0, reads=0, writes=0, flash_bytes=0;
double sc_time_stamp(){return double(cycles)*20;}
static std::unique_ptr<Vl06_joint_top> d;
static Bytes memory(64*1024*1024), flash(16*1024*1024,255), host, link;
static void check(bool value,const std::string& message){if(!value)throw std::runtime_error(message);}
static Bytes file(const std::string& path){std::ifstream f(path,std::ios::binary);check(bool(f),"open "+path);return Bytes(std::istreambuf_iterator<char>(f),{});}
static uint32_t u32(const uint8_t*p){return uint32_t(p[0])|(uint32_t(p[1])<<8)|(uint32_t(p[2])<<16)|(uint32_t(p[3])<<24);}
static uint32_t crc32(const uint8_t*p,size_t n){uint32_t c=~0u;for(size_t i=0;i<n;i++){c^=p[i];for(int k=0;k<8;k++)c=(c>>1)^(0xedb88320u&uint32_t(-int32_t(c&1)));}return ~c;}
static uint16_t crc16(const uint8_t*p,size_t n){uint16_t c=0xffff;for(size_t i=0;i<n;i++){c^=uint16_t(p[i])<<8;for(int k=0;k<8;k++)c=(c&0x8000)?uint16_t((c<<1)^0x1021):uint16_t(c<<1);}return c;}
static void fault_packet(const uint8_t*p){
 check(p[0]==0xd3&&p[1]==0xa4&&p[2]==4&&p[3]==40&&p[4]==4&&p[7]==128,"model fault framing");
 check((uint16_t(p[38])<<8|p[39])==crc16(p+2,36),"fault CRC16");
 check(p[5]==0&&p[6]==0&&p[36]==1&&p[37]==0,"fault identity or generation");
 for(int i=8;i<36;i++)check(p[i]==0,"fault contains stale frame/result data");
}
struct Serial {
 bool previous=true;int bit=-1,wait=0,div;uint8_t shift=0;Bytes* bytes;
 Serial(int divisor,Bytes* output):div(divisor),bytes(output){}
 void tick(bool tx){if(bit<0){if(previous&&!tx){bit=0;wait=div+div/2;shift=0;}}
 else if(!--wait){if(bit<8){shift|=uint8_t(tx)<<bit;bit++;wait=div;}else{check(tx,"UART stop bit");bytes->push_back(shift);bit=-1;}}previous=tx;}
};
static Serial hs(54,&host),ls(434,&link);
struct SpiFlash {
 bool previous_cs=true, previous_clock=false, unknown=false;
 int bits=0, phase=0, command=0, id_index=0;uint8_t rx=0, tx=255;uint32_t address=0;
 uint64_t transactions=0, reads=0;bool miso=true;
 void byte(uint8_t value){
  if(!phase){command=value;phase=1;
   check(command==0x9f||command==3||command==5,"unexpected SPI command/write during inference boot: "+std::to_string(command));
   if(command==0x9f){tx=unknown?255:0x20;id_index=1;}else tx=command==5?0:255;return;}
  if(command==0x9f){static const uint8_t id[3]={0x20,0xba,0x18};tx=unknown?255:(id_index<3?id[id_index]:255);id_index++;return;}
  if(command==5){tx=0;return;}
  if(phase<=3){address=(address<<8)|value;phase++;if(phase==4){check(address<flash.size(),"SPI read address");tx=flash[address];}return;}
  reads++;flash_bytes++;address++;check(address<flash.size(),"SPI read wraps");tx=flash[address];
 }
 void sample(){
  bool cs=d->flash_csn,clock=d->flash_sclk;
  if(cs){if(!previous_cs)transactions++;bits=0;phase=0;command=0;address=0;tx=255;rx=0;miso=true;}
  else if(previous_cs){bits=0;phase=0;command=0;address=0;tx=255;rx=0;miso=true;}
  if(!cs&&!previous_clock&&clock){rx=uint8_t((rx<<1)|d->flash_mosi);bits++;if(bits==8){byte(rx);bits=0;rx=0;}}
  if(!cs&&previous_clock&&!clock)miso=(tx>>(7-bits))&1;
  previous_cs=cs;previous_clock=clock;d->miso=miso;
 }
};
static SpiFlash spi;
static void tick(){
 d->clk=0;d->eval();bool request=d->line_req,write=d->line_write;uint32_t address=d->line_addr,word[4];std::memcpy(word,&d->line_wdata[0],16);d->line_done=0;
 if(request){check(!(address&15)&&address+16<=memory.size(),"DDR address");if(write){std::memcpy(memory.data()+address,word,16);writes++;}else{std::memcpy(&d->line_rdata[0],memory.data()+address,16);reads++;}d->line_done=1;}
 d->clk=1;d->eval();spi.sample();cycles++;hs.tick(d->uart_tx);ls.tick(d->link_return);
 check(!d->trap&&!d->fault,"CPU/DDR fault at cycle "+std::to_string(cycles));
 if(cycles%100000000==0)std::cout<<"TICK "<<cycles<<" SPIbytes="<<flash_bytes<<" reads="<<reads<<" writes="<<writes<<std::endl;
}
static void spin(uint64_t n){for(uint64_t i=0;i<n;i++)tick();}
static void sendbyte(uint8_t value){d->uart_rx=0;spin(54);for(int i=0;i<8;i++){d->uart_rx=(value>>i)&1;spin(54);}d->uart_rx=1;spin(54);}
static Bytes ping(){
 check(host.empty(),"old host reply");Bytes packet={'B','F','P','1',1,0,1,0,0,0,0,0};uint32_t crc=crc32(packet.data(),packet.size());for(int i=0;i<4;i++)packet.push_back(crc>>(8*i));for(auto b:packet)sendbyte(b);
 uint64_t start=cycles;while(host.size()<48){tick();check(cycles-start<1000000,"PING timeout");}
 check(host.size()==48&&!std::memcmp(host.data(),"BFP1",4)&&host[4]==129&&host[5]==0&&u32(host.data()+8)==32,"PING framing");
 check(u32(host.data()+44)==crc32(host.data(),44),"PING CRC");return Bytes(host.begin()+12,host.end()-4);
}
int main(int argc,char**argv){try{
 check(argc==5,"usage flash16MiB model.bfb valid|bad_header|bad_payload|unknown output.json");
 flash=file(argv[1]);Bytes model=file(argv[2]);std::string scenario=argv[3];bool valid=scenario=="valid";check(flash.size()==16*1024*1024,"flash capacity");
 check(valid||scenario=="bad_header"||scenario=="bad_payload"||scenario=="unknown","scenario");
 if(scenario=="bad_header")flash[0x800000+60]^=1;
 if(scenario=="bad_payload")flash[0x800100+model.size()/2]^=1;
 spi.unknown=scenario=="unknown";
 d.reset(new Vl06_joint_top);d->resetn=0;d->uart_rx=1;d->link_req=0;d->link_data=0;d->miso=1;d->line_done=0;spin(16);d->resetn=1;
 bool completed=false;uint64_t deadline=3000000000ull;
 while(cycles<deadline){tick();
  if(valid&&d->receive_enabled){completed=true;break;}
  if(!valid&&link.size()>=40){completed=true;break;}
 }
 check(completed,"cold boot deadline or expected activation absent");
 auto reply=ping();check(u32(reply.data())==5,"ABI mismatch");check(u32(reply.data()+8)==uint32_t(valid),"PING model_ready mismatch");
 if(valid){check(d->receive_enabled,"RX not enabled after model load");check(u32(reply.data()+16)==model.size(),"bundle size");
  check(std::equal(model.begin(),model.end(),memory.begin()),"Flash-loaded DDR bytes differ from model");
  check(flash_bytes>=model.size()+64,"model did not travel through SPI");
 }else{check(!d->receive_enabled,"bad Flash enabled RX");check(link.size()>=40&&link[0]==0xd3&&link[1]==0xa4&&link[4]==4&&link[7]==128,"model fault notice missing");
  for(size_t off=0;off+40<=link.size();off+=40)fault_packet(link.data()+off);
  if(scenario=="unknown")check(flash_bytes==0,"unknown JEDEC read a payload");
  if(scenario=="bad_header")check(flash_bytes==64,"bad header did not stop before payload");}
 std::ofstream out(argv[4]);out<<"{\n  \"passed\": true,\n  \"scenario\": \""<<scenario<<"\",\n  \"scope\": \"PRODUCTION_MAIN_PIN_LEVEL_SPI_FLASH_BOOT_BEHAVIORAL_DDR\",\n  \"cycles\": "<<cycles<<",\n  \"spi_read_bytes\": "<<flash_bytes<<",\n  \"spi_transactions\": "<<spi.transactions<<",\n  \"ddr_reads\": "<<reads<<",\n  \"ddr_writes\": "<<writes<<",\n  \"model_ready\": "<<(valid?"true":"false")<<",\n  \"no_spi_writes\": true\n}\n";
 std::cout<<"L06_FLASH_BOOT_PASS "<<scenario<<" cycles="<<cycles<<" SPIbytes="<<flash_bytes<<std::endl;d.reset();return 0;
 }catch(const std::exception& error){std::cerr<<"FAIL "<<error.what()<<" cycles="<<cycles<<" SPIbytes="<<flash_bytes<<std::endl;d.reset();return 1;}}
