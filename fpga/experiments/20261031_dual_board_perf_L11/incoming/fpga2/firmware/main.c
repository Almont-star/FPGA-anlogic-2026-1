#include "bface.h"
#include "accel.h"
#include <string.h>

#define MMIO(a) (*(volatile uint32_t *)(uintptr_t)(a))
#define UART_DATA 0x20000000u
#define UART_STATUS 0x20000004u
#define HW_STATUS 0x20000008u
#define PROGRESS 0x2000000cu
#define BUNDLE ((uint8_t*)0x10000000u)
#define FRAME ((uint8_t*)0x10800000u)
#define SCRATCH ((uint8_t*)0x10880000u)
#define ARENA ((int8_t*)0x11000000u)
#define PACKET_MAX 1024
#define UART_TIMEOUT 50000000u /* one second of CPU cycles between bytes */
static uint8_t packet[PACKET_MAX],header[12];
static uint32_t bundle_bytes,model_ready,image_ready,image_crc;
static uint64_t cycles(void){uint32_t a,b,c;do{__asm__ volatile("rdcycleh %0":"=r"(a));__asm__ volatile("rdcycle %0":"=r"(b));__asm__ volatile("rdcycleh %0":"=r"(c));}while(a!=c);return ((uint64_t)a<<32)|b;}
static uint32_t cycle32(void){uint32_t x;__asm__ volatile("rdcycle %0":"=r"(x));return x;}
static int getbyte(uint8_t *v,uint32_t timeout){uint32_t t=cycle32();while(!(MMIO(UART_STATUS)&1)){if(timeout&&(uint32_t)(cycle32()-t)>timeout)return -1;}*v=(uint8_t)MMIO(UART_DATA);return 0;}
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
 static const uint8_t magic[4]={'B','F','P','1'};uint32_t at=0;uint8_t b;
 while(at<4){getbyte(&b,0);if(b==magic[at])at++;else at=b=='B'?1:0;}
 memcpy(header,magic,4);for(int i=4;i<12;i++)if(getbyte(header+i,UART_TIMEOUT))return -1;
 uint32_t len=u32(header+8);if(len>PACKET_MAX)return -1;
 uint32_t crc=~0u;for(int i=0;i<12;i++)crc=bf_crc_update(crc,header[i]);
 for(uint32_t i=0;i<len;i++){if(getbyte(packet+i,UART_TIMEOUT))return -1;crc=bf_crc_update(crc,packet[i]);}
 uint8_t tail[4];for(int i=0;i<4;i++)if(getbyte(tail+i,UART_TIMEOUT))return -1;
 if((~crc)!=u32(tail)||(MMIO(UART_STATUS)&12))return -1;
 return (int)len;
}
int main(void){
 MMIO(PROGRESS)=0;MMIO(UART_STATUS)=12;
 for(;;){
  int n=receive();if(n<0){MMIO(UART_STATUS)=12;continue;}
  uint8_t cmd=header[4];uint16_t seq=(uint16_t)(header[6]|(header[7]<<8));uint32_t err=0,reply_data[8]={0};
  if(header[5])err=1;
  else if(cmd==1){reply_data[0]=BF_VERSION;reply_data[1]=MMIO(HW_STATUS);reply_data[2]=model_ready;reply_data[3]=image_ready;reply_data[4]=bundle_bytes;reply_data[5]=model_ready?((BFHeader*)BUNDLE)->crc:0;reply_data[6]=50000000;reply_data[7]=MMIO(PROGRESS);reply(cmd,0,seq,reply_data,32);continue;}
  else if(cmd==2){if(n<5||!(MMIO(HW_STATUS)&1))err=2;else{uint32_t off=u32(packet),count=(uint32_t)n-4;model_ready=0;if(off>BF_MAX_BUNDLE||count>BF_MAX_BUNDLE-off)err=3;else memcpy(BUNDLE+off,packet+4,count);}}
  else if(cmd==3){model_ready=0;if(n!=4)err=4;else{bundle_bytes=u32(packet);int e=bf_validate(BUNDLE,bundle_bytes);if(e)err=(uint32_t)(200-e);else {
 const BFHeader *h=(const void*)BUNDLE;
 if(
 bf_accel_capable((const Net*)(BUNDLE+h->id)))err=230;
 else if(bf_accel_sync())err=231;else model_ready=1;
 }}}
  else if(cmd==4){if(n<5||!(MMIO(HW_STATUS)&1))err=5;else{uint32_t off=u32(packet),count=(uint32_t)n-4;image_ready=0;if(off>BF_FRAME_BYTES||count>BF_FRAME_BYTES-off)err=6;else memcpy(FRAME+off,packet+4,count);}}
  else if(cmd==9){image_ready=0;if(n!=4)err=7;else{image_crc=bf_crc32(FRAME,BF_FRAME_BYTES);if(u32(packet)!=image_crc)err=7;else image_ready=1;}}
  else if(cmd==5){
   BFResult r;memset(&r,0,sizeof(r));r.word[0]=BF_MAGIC;r.word[1]=BF_SYSTEM_ERROR;r.word[2]=~0u;
   uint64_t start=cycles();if(!model_ready||!image_ready||(MMIO(HW_STATUS)&2))r.word[24]=20;
   else if(bf_run_verified(BUNDLE,FRAME,ARENA,SCRATCH,&r,progress,image_crc))r.word[24]|=0x100u;
   uint64_t elapsed=cycles()-start;r.word[21]=(uint32_t)elapsed;r.word[22]=(uint32_t)(elapsed>>32);
   if(MMIO(HW_STATUS)&2){r.word[1]=BF_SYSTEM_ERROR;r.word[2]=~0u;r.word[24]=21;}
   reply(cmd,0,seq,&r,sizeof(r));continue;
  }
  else if(cmd==10){ /* Explicit profile: refuse silent 384/112 mismatches. */
   if(n)err=11;else{reply_data[0]=BF_FIXED_PROFILE;reply_data[1]=1;reply_data[2]=BF_FRAME;reply_data[3]=BF_FRAME;
    reply_data[4]=3;reply_data[5]=BF_FRAME_BYTES;reply_data[6]=BF_VERSION;reply_data[7]=BF_FIXED_FLAG;
    reply(cmd,0,seq,reply_data,32);continue;}
  }
  else err=10;
  if(MMIO(HW_STATUS)&2){model_ready=0;image_ready=0;if(!err)err=22;}
  reply(cmd,err?1:0,seq,&err,4);
 }
}
