
#include "bface.h"
#include "l06_result.h"
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
static uint32_t regs[8],hw,model_ready=1,last_id,last_crc,have_last,fault_state=4,last_fault_notice,image_ready,image_crc;
static uint8_t wire[43200],frame[442368],bundle[128],scratch[16],arena[16];
static uint8_t cached_ack[16],cached_result[40],stream[256];
static unsigned sent,runs;static uint32_t now=100000000,actual_crc;static int fail_run;
#define LINK(i) regs[i]
#define MMIO(a) hw
#define HW_STATUS 0
#define WIRE wire
#define FRAME frame
#define BUNDLE bundle
#define SCRATCH scratch
#define ARENA ((int8_t*)arena)
static uint64_t cycles(void){return now;}
static uint32_t cycle32(void){return now;}
static void bf_accel_set_deadline(uint32_t x){(void)x;}
static void progress(uint32_t x){(void)x;}
static void linkbyte(uint8_t b){if(sent>=sizeof(stream))abort();stream[sent++]=b;}
static void p32(uint8_t *p,uint32_t x){for(int i=0;i<4;i++)p[i]=(uint8_t)(x>>(8*i));}
uint32_t bf_crc32(const void *p,uint32_t n){(void)p;(void)n;return actual_crc;}
void l06_letterbox(const uint8_t *a,uint8_t *b){(void)a;(void)b;}
int l06_bbox(const int32_t a[4],uint16_t b[4]){(void)a;b[0]=10;b[1]=20;b[2]=30;b[3]=40;return 0;}
int bf_run_verified(const void *b,const uint8_t *f,int8_t *a,uint8_t *s,BFResult *r,BFProgress p,uint32_t c){
 (void)b;(void)f;(void)a;(void)s;(void)p;(void)c;runs++;
 r->word[1]=BF_REGISTERED;r->word[3]=1;r->word[4]=25000;r->word[19]=27000;r->word[20]=65534;if(fail_run){r->word[1]=BF_SYSTEM_ERROR;return -1;}return 0;
}
static int samebytes(const uint8_t *a,const uint8_t *b,unsigned n){for(unsigned i=0;i<n;i++)if(a[i]!=b[i])return 0;return 1;}
static void check(int ok,const char *s){if(!ok){fprintf(stderr,"FAIL %s\n",s);exit(1);}}
static void prepare(uint32_t id,uint32_t crc){regs[0]=4;regs[1]=id;regs[2]=actual_crc=crc;regs[3]=2;sent=0;}
static void p16(uint8_t *p,uint16_t x){p[0]=(uint8_t)x;p[1]=(uint8_t)(x>>8);}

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
 uint64_t start=cycles();int inference_fault=0,link_fault=0;bf_accel_set_deadline((uint32_t)start);
 if(model_ready&&!(MMIO(HW_STATUS)&2)){
  image_ready=image_crc=0;
  for(uint32_t i=0;i<43200;i++){LINK(4)=i;WIRE[i]=(uint8_t)LINK(5);}
  if(bf_crc32(WIRE,43200)!=crc){r.word[24]=30;link_fault=1;}
  else{
   l06_letterbox(WIRE,FRAME);
   if(bf_run_verified(BUNDLE,FRAME,ARENA,SCRATCH,&r,progress,crc)<0){r.word[24]|=0x100u;inference_fault=1;model_ready=0;LINK(6)=4;}
  }
 }
 uint64_t elapsed=cycles()-start;uint32_t ms=(uint32_t)(elapsed/50000u);
 if(elapsed>1500000000ull||(MMIO(HW_STATUS)&2)){r.word[1]=BF_SYSTEM_ERROR;r.word[24]=31;inference_fault=1;model_ready=0;}
 if(inference_fault)fault_state=6;
 ack(cached_ack,id,counts);L06Result out={0};out.flags=1;out.frame_id=id;out.pixel_crc=crc;out.inference_ms=ms;
 uint8_t state=r.word[1]==BF_NO_FACE?0:r.word[1]==BF_REGISTERED?1:r.word[1]==BF_UNKNOWN?2:r.word[1]==BF_QUALITY?3:6;
 if(link_fault)state=5;else if(!model_ready&&!inference_fault)state=4;
 out.state=state;out.identity=state==1?(uint8_t)r.word[3]:0;out.warning=state==1?(out.identity!=1):(state==2);
 if(state==1||state==2){
  int32_t box[4]={(int32_t)r.word[5],(int32_t)r.word[6],(int32_t)r.word[7],(int32_t)r.word[8]};uint16_t mapped[4];
  if((state==1&&(r.word[3]<1||r.word[3]>3))||l06_bbox(box,mapped)){out.state=3;out.identity=out.warning=0;}
  else{out.x=mapped[0];out.y=mapped[1];out.width=mapped[2];out.height=mapped[3];}
 }
 out.detection=r.word[4]>32767?32767:(uint16_t)r.word[4];
 int32_t score=(int32_t)r.word[19];out.score=(int16_t)(score>32767?32767:(score< -32768?-32768:score));out.margin=r.word[20]>65534?65534:(uint16_t)r.word[20];
 if(l06_encode_result(&out,cached_result)){memset(&out,0,sizeof(out));out.state=6;out.flags=1;out.frame_id=id;out.pixel_crc=crc;out.inference_ms=ms;l06_encode_result(&out,cached_result);}

 last_id=id;last_crc=crc;have_last=1;send_link();
}

int main(void){
 uint8_t save[56];
 image_ready=1;image_crc=0xdeadbeef;prepare(7,0x11223344);gpio_frame();check(image_ready==0&&image_crc==0,"GPIO image invalidates stale host image");check(runs==1&&sent==56&&stream[0]==0xd3&&stream[1]==0x91&&stream[16]==0xd3&&stream[17]==0xa4&&stream[20]==1&&stream[21]==1,"normal ACK+result");
 check(stream[40]==0xfe&&stream[41]==0xff&&regs[6]==3,"full margin and enable");memcpy(save,stream,56);
 prepare(7,0x11223344);gpio_frame();check(runs==1&&sent==56&&samebytes(save,stream,56),"same ID same CRC exact cache replay");
 prepare(7,0x55667788);gpio_frame();check(runs==1&&sent==56&&stream[20]==5&&stream[23]==1&&stream[48]==0x88,"same ID changed CRC link fault, no inference");
 prepare(7,0x11223344);gpio_frame();check(runs==1&&samebytes(save,stream,56),"conflict does not poison cache");
 prepare(8,0x11223344);gpio_frame();check(runs==2&&stream[20]==1,"next ID executes");
 prepare(9,0x12345678);actual_crc=0;gpio_frame();check(runs==2&&stream[20]==5,"readback CRC mismatch rejects inference");
 prepare(10,0x12345678);fail_run=1;gpio_frame();check(runs==3&&stream[20]==6&&stream[23]==1&&model_ready==0&&regs[6]==4,"bound inference fault ACK+result disables receiver");
 sent=0;fault_notice();check(sent==40&&stream[4]==6&&stream[7]==0x80,"unsolicited inference notice");
 for(unsigned i=8;i<36;i++)check(stream[i]==0,"fault semantic payload zero");
 sent=0;model_ready=0;fault_state=4;now+=50000001;fault_notice();check(sent==40&&stream[4]==4&&stream[7]==0x80,"model update/boot fault notice");
 sent=0;fault_notice();check(sent==0,"fault notice throttle");
 puts("PASS firmware_protocol_host actual gpio_frame/cache/ack/codec; CNN/DDR/MMIO are test doubles");return 0;
}
