#include "bface.h"
#include "l08_profile.h"
#include "l11_profile.h"
#include "accel.h"
#include "l06_flash.h"
#include "l06_result.h"
#include <string.h>

#define MMIO(a) (*(volatile uint32_t *)(uintptr_t)(a))
#define UART_DATA 0x20000000u
#define UART_STATUS 0x20000004u
#define HW_STATUS 0x20000008u
#define PROGRESS 0x2000000cu
#define BUNDLE ((uint8_t*)0x10000000u)
#define FRAME ((uint8_t*)0x10800000u)
#define SCRATCH ((uint8_t*)0x10880000u)
#define WIRE ((uint8_t*)0x10900000u)
#define LINK(i) MMIO(0x20000200u+4u*(i))
#define ARENA ((int8_t*)0x11000000u)
#define PACKET_MAX 1024
#define UART_TIMEOUT 50000000u /* one second of CPU cycles between bytes */
static uint8_t packet[PACKET_MAX],header[12];
static uint32_t bundle_bytes,model_ready,image_ready,image_crc;
static uint8_t cached_ack[16],cached_result[40];
static uint32_t last_id,last_crc,have_last;
static uint32_t fault_state=4,last_fault_notice;
static uint64_t cycles(void){uint32_t a,b,c;do{__asm__ volatile("rdcycleh %0":"=r"(a));__asm__ volatile("rdcycle %0":"=r"(b));__asm__ volatile("rdcycleh %0":"=r"(c));}while(a!=c);return ((uint64_t)a<<32)|b;}
static uint32_t cycle32(void){uint32_t x;__asm__ volatile("rdcycle %0":"=r"(x));return x;}
static int getbyte(uint8_t *v,uint32_t timeout){uint32_t t=cycle32();while(!(MMIO(UART_STATUS)&1)){if(timeout&&(uint32_t)(cycle32()-t)>timeout)return -1;}*v=(uint8_t)MMIO(UART_DATA);return 0;}
static int receive_byte(uint8_t *v,uint32_t start){uint32_t elapsed=cycle32()-start;return elapsed>=UART_TIMEOUT?-1:getbyte(v,UART_TIMEOUT-elapsed);}
static void putbyte(uint8_t x){while(!(MMIO(UART_STATUS)&2));MMIO(UART_DATA)=x;}
static uint32_t u32(const uint8_t *p){return (uint32_t)p[0]|((uint32_t)p[1]<<8)|((uint32_t)p[2]<<16)|((uint32_t)p[3]<<24);}
static void p32(uint8_t *p,uint32_t x){for(int i=0;i<4;i++)p[i]=(uint8_t)(x>>(8*i));}
static void reply(uint8_t cmd,uint8_t error,uint16_t seq,const void *data,uint32_t len){
 uint8_t h[12]={'B','F','P','1',cmd|128u,error,(uint8_t)seq,(uint8_t)(seq>>8),0,0,0,0};p32(h+8,len);
 uint32_t c=~0u;for(int i=0;i<12;i++){putbyte(h[i]);c=bf_crc_update(c,h[i]);}
 const uint8_t *p=data;for(uint32_t i=0;i<len;i++){putbyte(p[i]);c=bf_crc_update(c,p[i]);}c=~c;for(int i=0;i<4;i++)putbyte((uint8_t)(c>>(8*i)));
}
static void progress(uint32_t op){MMIO(PROGRESS)=op;}
static int receive(void){
 static const uint8_t magic[4]={'B','F','P','1'};uint32_t at=0,start=cycle32();uint8_t b;
 if(!(MMIO(UART_STATUS)&1))return -2;
 while(at<4){if(receive_byte(&b,start))return -1;if(b==magic[at])at++;else at=b=='B'?1:0;}
 memcpy(header,magic,4);for(int i=4;i<12;i++)if(receive_byte(header+i,start))return -1;
 uint32_t len=u32(header+8);if(len>PACKET_MAX)return -1;
 uint32_t crc=~0u;for(int i=0;i<12;i++)crc=bf_crc_update(crc,header[i]);
 for(uint32_t i=0;i<len;i++){if(receive_byte(packet+i,start))return -1;crc=bf_crc_update(crc,packet[i]);}
 uint8_t tail[4];for(int i=0;i<4;i++)if(receive_byte(tail+i,start))return -1;
 if((~crc)!=u32(tail)||(MMIO(UART_STATUS)&12))return -1;
 return (int)len;
}
static int activate_model(void){
 if(!(MMIO(HW_STATUS)&1)||bf_validate(BUNDLE,bundle_bytes))return -1;
 const BFHeader *h=(const void*)BUNDLE;bf_accel_clear_deadline();
 if(bf_accel_capable((const Net*)(BUNDLE+h->det))||bf_accel_capable((const Net*)(BUNDLE+h->id))||bf_accel_sync())return -1;
 model_ready=1;image_ready=0;have_last=0;fault_state=4;LINK(6)=3;return 0;
}
static void p16(uint8_t *p,uint16_t x){p[0]=(uint8_t)x;p[1]=(uint8_t)(x>>8);}

static void linkbyte(uint8_t b){while(!(LINK(0)&4));LINK(7)=b;}
static void send_bytes(const uint8_t *ack,const uint8_t *result){
 for(uint32_t i=0;i<16;i++)linkbyte(ack[i]);
 for(uint32_t i=0;i<40;i++)linkbyte(result[i]);
 while(!(LINK(0)&4));LINK(6)=model_ready?3:4;
}
static void send_link(void){send_bytes(cached_ack,cached_result);}
static void fault_notice(void){
 if(model_ready||(uint32_t)(cycle32()-last_fault_notice)<50000000u)return;
 uint8_t bytes[40];L06Result r={0};r.state=(uint8_t)fault_state;r.flags=0x80;
 if(!l06_encode_result(&r,bytes)){for(uint32_t i=0;i<40;i++)linkbyte(bytes[i]);}
 last_fault_notice=cycle32();
}
static void ack(uint8_t a[16],uint32_t id,uint32_t counts){
 memset(a,0,16);a[0]=0xd3;a[1]=0x91;a[2]=2;a[3]=7;p32(a+4,id);p16(a+8,43200);p32(a+10,counts);
 uint16_t c=l06_crc16(a+2,12);a[14]=(uint8_t)(c>>8);a[15]=(uint8_t)c;
}
static void gpio_frame(void){
 uint32_t id=LINK(1),crc=LINK(2),counts=LINK(3);
 if(have_last&&id==last_id){
  if(crc==last_crc)send_link();
  else{uint8_t a[16],b[40];L06Result conflict={0};ack(a,id,counts);conflict.state=5;conflict.flags=1;conflict.frame_id=id;conflict.pixel_crc=crc;l06_encode_result(&conflict,b);send_bytes(a,b);}
  return;
 }
 BFResult r;memset(&r,0,sizeof(r));r.word[1]=BF_SYSTEM_ERROR;
 l08_profile_begin(id);
 uint64_t start=cycles();uint32_t phase=(uint32_t)start;int inference_fault=0,link_fault=0;bf_accel_set_deadline((uint32_t)start);
 if(model_ready&&!(MMIO(HW_STATUS)&2)){
  image_ready=image_crc=0;
  for(uint32_t i=0;i<43200;i++){LINK(4)=i;WIRE[i]=(uint8_t)LINK(5);}
  uint32_t actual_crc=bf_crc32(WIRE,43200);l08_pending[8]=l08_tick()-phase;
  if(actual_crc!=crc){r.word[24]=30;link_fault=1;}
  else{
   phase=l08_tick();
   if(!L08_FUSED_PREPROCESS)l06_letterbox(WIRE,FRAME);
   l08_pending[9]=l08_tick()-phase;
   if(bf_run_wire_verified(BUNDLE,WIRE,FRAME,ARENA,SCRATCH,&r,progress,crc)<0){r.word[24]|=0x100u;inference_fault=1;model_ready=0;LINK(6)=4;}
  }
 }
 uint64_t elapsed=cycles()-start;uint32_t ms=(uint32_t)(elapsed/50000u);
 if(elapsed>1500000000ull||(MMIO(HW_STATUS)&2)){r.word[1]=BF_SYSTEM_ERROR;r.word[24]=31;inference_fault=1;model_ready=0;}
 if(inference_fault)fault_state=6;
 ack(cached_ack,id,counts);L06Result out={0};out.flags=1;out.frame_id=id;out.pixel_crc=crc;out.inference_ms=ms;
 uint8_t state=r.word[1]==BF_NO_FACE?0:r.word[1]==BF_REGISTERED?1:r.word[1]==BF_UNKNOWN?2:r.word[1]==BF_QUALITY?3:6;
 if(link_fault)state=5;else if(!model_ready&&!inference_fault)state=4;
 out.state=state;out.identity=state==1?(uint8_t)r.word[3]:0;out.warning=state==1?(uint8_t)(r.word[2]&1u):(state==2);
 if(state==1||state==2){
  int32_t box[4]={(int32_t)r.word[5],(int32_t)r.word[6],(int32_t)r.word[7],(int32_t)r.word[8]};uint16_t mapped[4];
  if((state==1&&(r.word[3]<1||r.word[3]>3))||l06_bbox(box,mapped)){out.state=3;out.identity=out.warning=0;}
  else{out.x=mapped[0];out.y=mapped[1];out.width=mapped[2];out.height=mapped[3];}
 }
 out.detection=r.word[4]>32767?32767:(uint16_t)r.word[4];
 int32_t score=(int32_t)r.word[19];out.score=(int16_t)(score>32767?32767:(score< -32768?-32768:score));out.margin=r.word[20]>65534?65534:(uint16_t)r.word[20];
 if(l06_encode_result(&out,cached_result)){memset(&out,0,sizeof(out));out.state=6;out.flags=1;out.frame_id=id;out.pixel_crc=crc;out.inference_ms=ms;l06_encode_result(&out,cached_result);}

 last_id=id;last_crc=crc;have_last=1;phase=l08_tick();send_link();
 l08_profile_finish(out.state,elapsed,l08_tick()-phase);
}
int main(void){
 /* main never returns; both fixed buffers are covered by the ELF stack audit. */
 uint32_t network_metrics[2*L11_METRIC_WORDS]={0};
 l11_pending=network_metrics;l11_last=network_metrics+L11_METRIC_WORDS;
 MMIO(PROGRESS)=0;MMIO(UART_STATUS)=12;LINK(6)=4;
 /* Keep host diagnostics serviceable after a failed or absent flash model. */
 uint32_t wait_start=cycle32();while(!(MMIO(HW_STATUS)&1)&&(uint32_t)(cycle32()-wait_start)<500000000u);
 if((MMIO(HW_STATUS)&1)&&!l06_flash_boot(BUNDLE,BF_MAX_BUNDLE,&bundle_bytes))activate_model();
 for(;;){
  fault_notice();
  if(model_ready&&(LINK(0)&1)&&!(MMIO(UART_STATUS)&1)){gpio_frame();continue;}
  int n=receive();if(n<0){if(n==-1)MMIO(UART_STATUS)=12;continue;}
  uint8_t cmd=header[4];uint16_t seq=(uint16_t)(header[6]|(header[7]<<8));uint32_t err=0,reply_data[8]={0};
  if(header[5])err=1;
  else if(cmd>=0x20&&cmd<=0x25){
   if(cmd>=0x22){model_ready=image_ready=0;have_last=0;fault_state=4;LINK(6)=4;}
   uint32_t len=PACKET_MAX;int e=l06_flash_command(cmd,packet,(uint32_t)n,packet,&len);
   if(e){reply_data[0]=(uint32_t)(-e);reply(cmd,1,seq,reply_data,4);}else reply(cmd,0,seq,packet,len);
   continue;
  }
  else if(cmd==1){reply_data[0]=BF_VERSION;reply_data[1]=MMIO(HW_STATUS);reply_data[2]=model_ready;reply_data[3]=image_ready;reply_data[4]=bundle_bytes;reply_data[5]=model_ready?((BFHeader*)BUNDLE)->crc:0;reply_data[6]=50000000;reply_data[7]=MMIO(PROGRESS);reply(cmd,0,seq,reply_data,32);continue;}
  else if(cmd==2){model_ready=0;fault_state=4;LINK(6)=4;if(n<5||!(MMIO(HW_STATUS)&1))err=2;else{uint32_t off=u32(packet),count=(uint32_t)n-4;if(off>BF_MAX_BUNDLE||count>BF_MAX_BUNDLE-off)err=3;else memcpy(BUNDLE+off,packet+4,count);}}
  else if(cmd==3){model_ready=0;fault_state=4;LINK(6)=4;if(n!=4)err=4;else{bundle_bytes=u32(packet);if(activate_model())err=230;}}
  else if(cmd==4){if(n<5||!(MMIO(HW_STATUS)&1))err=5;else{uint32_t off=u32(packet),count=(uint32_t)n-4;image_ready=0;if(off>BF_FRAME_BYTES||count>BF_FRAME_BYTES-off)err=6;else memcpy(FRAME+off,packet+4,count);}}
  else if(cmd==9){image_ready=0;if(n!=4)err=7;else{image_crc=bf_crc32(FRAME,BF_FRAME_BYTES);if(u32(packet)!=image_crc)err=7;else image_ready=1;}}
  else if(cmd==5){
   BFResult r;memset(&r,0,sizeof(r));r.word[0]=BF_MAGIC;r.word[1]=BF_SYSTEM_ERROR;r.word[2]=~0u;
   uint64_t start=cycles();bf_accel_set_deadline(cycle32());if(!model_ready||!image_ready||(MMIO(HW_STATUS)&2))r.word[24]=20;
   else if(bf_run_verified(BUNDLE,FRAME,ARENA,SCRATCH,&r,progress,image_crc)<0){r.word[24]|=0x100u;model_ready=0;fault_state=6;LINK(6)=4;}
   uint64_t elapsed=cycles()-start;
   if(elapsed>1500000000ull||(MMIO(HW_STATUS)&2)){memset(&r,0,sizeof(r));r.word[0]=BF_MAGIC;r.word[1]=BF_SYSTEM_ERROR;r.word[2]=~0u;r.word[24]=elapsed>1500000000ull?31:21;model_ready=0;fault_state=6;LINK(6)=4;}
   r.word[21]=(uint32_t)elapsed;r.word[22]=(uint32_t)(elapsed>>32);
   reply(cmd,0,seq,&r,sizeof(r));continue;
  }
  else if(cmd==0x0b){
   if(n)err=11;else{reply(cmd,0,seq,l08_last,sizeof(l08_last));continue;}
  }
  else if(cmd==0x0c){
   if(n)err=11;else{
    uint32_t snapshot[L11_PROFILE_WORDS];
    memcpy(snapshot,l08_last,sizeof(l08_last));
    memcpy(snapshot+L08_PROFILE_WORDS,l11_last,L11_METRIC_WORDS*4u);
    snapshot[L11_PROFILE_WORDS-1]=1; /* Network extension version. */
    reply(cmd,0,seq,snapshot,sizeof(snapshot));continue;
   }
  }
  else if(cmd==10){
   if(n)err=11;else{reply_data[0]=BF_FIXED_PROFILE;reply_data[1]=1;reply_data[2]=BF_FRAME;reply_data[3]=BF_FRAME;reply_data[4]=3;reply_data[5]=BF_FRAME_BYTES;reply_data[6]=BF_VERSION;reply_data[7]=BF_FIXED_FLAG;reply(cmd,0,seq,reply_data,32);continue;}
  }
  else err=10;
  if(MMIO(HW_STATUS)&2){model_ready=0;image_ready=0;fault_state=6;LINK(6)=4;if(!err)err=22;}
  reply(cmd,err?1:0,seq,&err,4);
 }
}
