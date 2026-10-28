/* Execute production main.c control flow with deterministic UART/MMIO/clock hooks.
 * CNN execution is injected here; this is not a hardware or real-timer proof. */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <assert.h>
#include <setjmp.h>
#include "bface.h"
#include "accel.h"
#include "l06_flash.h"
static uint8_t test_bundle[BF_MAX_BUNDLE],test_frame[BF_FRAME_BYTES];
static uint8_t test_wire[43200],test_scratch[65536];
static int8_t test_arena[1024];
static uint32_t test_bundle_size,regs[256];
static uint64_t test_clock,run_cycles;
static uint32_t run_calls,run_error,hw_fault_after,run_crc,gpio_pending;
static uint8_t input[2048],output[4096],link_output[4096];
static uint32_t input_size,input_pos,output_size,link_size,reply_start,replies,want_replies;
static int gpio_after_commit;
static jmp_buf finished;
static volatile uint32_t *test_mmio(uintptr_t a);
static int test_getbyte(uint8_t *v,uint32_t timeout);
static void test_putbyte(uint8_t v);
static void test_linkbyte(uint8_t v);
#define main production_main
#include "main_under_test.inc"
#undef main
static volatile uint32_t *test_mmio(uintptr_t a){
 assert(a>=0x20000000u&&a<0x20000400u);
 uint32_t n=(uint32_t)(a-0x20000000u)/4;
 if(a==UART_STATUS)regs[n]=2u|(input_pos<input_size);
 if(a==0x20000200u)regs[n]=4u|gpio_pending;
 return &regs[n];
}
static int test_getbyte(uint8_t *v,uint32_t timeout){
 (void)timeout;assert(input_pos<input_size);*v=input[input_pos++];return 0;
}
static void test_putbyte(uint8_t v){
 assert(output_size<sizeof(output));output[output_size++]=v;
 if(output_size>=reply_start+12){
  uint32_t payload=u32(output+reply_start+8);
  if(output_size==reply_start+16+payload){
   replies++;reply_start=output_size;
   if(replies==1&&gpio_after_commit)gpio_pending=1;
   if(replies==want_replies)longjmp(finished,1);
  }
 }
}
static void test_linkbyte(uint8_t v){
 assert(link_size<sizeof(link_output));link_output[link_size++]=v;
 if(link_size%56==0)gpio_pending=0;
}
int bf_accel_capable(const Net *n){(void)n;return 0;}
int bf_accel_sync(void){return 0;}
void bf_accel_set_deadline(uint32_t n){(void)n;}
void bf_accel_clear_deadline(void){}
int bf_accel_net(const Net *n,int8_t *a,const int8_t *i,BFProgress p){(void)n;(void)a;(void)i;(void)p;abort();}
int l06_flash_boot(uint8_t *dst,uint32_t capacity,uint32_t *size){assert(dst==test_bundle&&capacity>=test_bundle_size);*size=test_bundle_size;return 0;}
int l06_flash_command(uint8_t c,const uint8_t *p,uint32_t n,uint8_t *o,uint32_t *s){(void)c;(void)p;(void)n;(void)o;(void)s;abort();}
int bf_run_verified(const void *b,const uint8_t *f,int8_t *a,uint8_t *s,BFResult *r,BFProgress p,uint32_t crc){
 (void)b;(void)f;(void)a;(void)s;(void)p;run_calls++;run_crc=crc;test_clock+=run_cycles;
 memset(r,0,sizeof(*r));r->word[0]=BF_MAGIC;
 if(run_error){r->word[1]=BF_SYSTEM_ERROR;r->word[2]=~0u;r->word[24]=10;return -1;}
 r->word[1]=BF_REGISTERED;r->word[3]=1;r->word[4]=20000;
 r->word[5]=100;r->word[6]=100;r->word[7]=200;r->word[8]=250;
 r->word[19]=25000;r->word[20]=40000;
 if(hw_fault_after)regs[(HW_STATUS-0x20000000u)/4]|=2;
 return 0;
}
static void reset_case(void){
 memset(regs,0,sizeof(regs));regs[(HW_STATUS-0x20000000u)/4]=1;
 memset(test_frame,17,sizeof(test_frame));memset(test_wire,0,sizeof(test_wire));
 memset(output,0,sizeof(output));memset(link_output,0,sizeof(link_output));
 test_clock=1000000;run_cycles=1000;run_calls=run_error=hw_fault_after=run_crc=0;
 gpio_pending=0;input_size=input_pos=output_size=link_size=reply_start=replies=0;want_replies=2;gpio_after_commit=0;
 bundle_bytes=model_ready=image_ready=image_crc=last_id=last_crc=have_last=0;
 fault_state=4;last_fault_notice=0;
 regs[0x204/4]=7;regs[0x208/4]=bf_crc32(test_wire,43200);
}
static void command(uint8_t c,const uint8_t *p,uint32_t n){
 uint8_t *b=input+input_size;assert(input_size+n+16<sizeof(input));
 b[0]='B';b[1]='F';b[2]='P';b[3]='1';b[4]=c;b[5]=0;b[6]=c;b[7]=0;p32(b+8,n);memcpy(b+12,p,n);
 p32(b+12+n,bf_crc32(b,n+12));input_size+=n+16;
}
static BFResult host_run(void){
 uint8_t crc[4];p32(crc,bf_crc32(test_frame,sizeof(test_frame)));command(9,crc,4);command(5,crc,0);
 if(!setjmp(finished)){production_main();abort();}
 assert(replies==2&&output[4]==(9|128)&&output[5]==0);
 uint32_t at=16+u32(output+8);assert(output[at+4]==(5|128)&&output[at+5]==0&&u32(output+at+8)==sizeof(BFResult));
 assert(bf_crc32(output+at,sizeof(BFResult)+12)==u32(output+at+12+sizeof(BFResult)));
 BFResult r;memcpy(&r,output+at+12,sizeof(r));return r;
}
static void no_identity(const BFResult *r){assert(r->word[1]==BF_SYSTEM_ERROR&&r->word[2]==~0u&&r->word[3]==0);for(int i=5;i<=8;i++)assert(r->word[i]==0);}
static void disabled(void){assert(!model_ready&&fault_state==6&&regs[0x218/4]==4);}
static void link_result(uint32_t at,uint8_t state,uint32_t crc){
 assert(link_size>=at+56);uint8_t *a=link_output+at,*r=a+16;
 assert(a[0]==0xd3&&a[1]==0x91&&a[2]==2&&a[3]==7&&u32(a+4)==7);
 assert(l06_crc16(a+2,12)==((a[14]<<8)|a[15]));
 assert(r[0]==0xd3&&r[1]==0xa4&&r[2]==4&&r[3]==40&&r[4]==state&&r[7]==1&&u32(r+8)==7&&u32(r+32)==crc);
 assert(l06_crc16(r+2,36)==((r[38]<<8)|r[39]));
 if(state!=1){assert(r[5]==0&&r[6]==0);for(int i=12;i<20;i++)assert(r[i]==0);}
}
static void passed(const char *name){printf("PASS %s\n",name);}
int main(int argc,char **argv){
 assert(argc==2);FILE *f=fopen(argv[1],"rb");assert(f);test_bundle_size=(uint32_t)fread(test_bundle,1,sizeof(test_bundle),f);assert(!ferror(f)&&feof(f));fclose(f);assert(bf_validate(test_bundle,test_bundle_size)==0);
 reset_case();run_cycles=1450000000ull;BFResult r=host_run();assert(r.word[1]==BF_REGISTERED&&r.word[3]==1&&model_ready&&run_calls==1);passed("host_29_seconds_success");
 reset_case();run_cycles=1500000000ull;r=host_run();assert(r.word[1]==BF_REGISTERED&&r.word[3]==1&&model_ready);passed("host_exact_30_seconds_matches_gpio_boundary");
 reset_case();run_cycles=1500000001ull;r=host_run();no_identity(&r);disabled();assert(r.word[24]==31&&r.word[21]==1500000001u&&r.word[22]==0);passed("host_over_30_seconds_rejects_precomputed_identity");
 reset_case();test_clock=0xfffffff0ull;run_cycles=1500000001ull;r=host_run();no_identity(&r);disabled();assert(r.word[24]==31&&r.word[21]==1500000001u);passed("host_timeout_across_cycle32_wrap");
 reset_case();run_cycles=0x100000001ull;r=host_run();no_identity(&r);disabled();assert(r.word[21]==1&&r.word[22]==1);passed("host_full_64bit_elapsed_is_not_truncated");
 reset_case();hw_fault_after=1;r=host_run();no_identity(&r);disabled();assert(r.word[24]==21&&r.word[4]==0&&r.word[19]==0&&r.word[20]==0);passed("late_hardware_fault_clears_identity_bbox_and_scores");
 reset_case();run_error=1;r=host_run();no_identity(&r);disabled();assert(r.word[24]==(10|0x100));passed("inference_failure_disables_rx_without_identity");
 reset_case();gpio_after_commit=1;r=host_run();no_identity(&r);assert(r.word[24]==20&&run_calls==1&&image_ready==0&&image_crc==0&&model_ready);link_result(0,1,regs[0x208/4]);passed("gpio_overwrite_invalidates_committed_host_image_and_crc");
 reset_case();model_ready=1;image_ready=1;image_crc=123;regs[0x208/4]^=1;gpio_frame();assert(run_calls==0&&!image_ready&&!image_crc&&model_ready);link_result(0,5,regs[0x208/4]);passed("wire_crc_error_has_no_inference_or_identity");
 reset_case();model_ready=1;gpio_frame();link_result(0,1,regs[0x208/4]);assert(run_calls==1);image_ready=1;image_crc=123;gpio_frame();link_result(56,1,regs[0x208/4]);assert(run_calls==1&&image_ready==1&&image_crc==123);for(int i=0;i<56;i++)assert(link_output[i]==link_output[56+i]);passed("same_id_same_crc_replays_identical_packet_without_overwrite");
 regs[0x208/4]^=1;gpio_frame();link_result(112,5,regs[0x208/4]);assert(run_calls==1&&image_ready==1&&image_crc==123&&last_crc!=regs[0x208/4]);passed("same_id_different_crc_rejected_preserving_cache");
 reset_case();model_ready=1;run_cycles=1500000001ull;gpio_frame();link_result(0,6,regs[0x208/4]);disabled();passed("gpio_original_30_seconds_error_policy_retained");
 reset_case();model_ready=0;fault_state=6;test_clock=50000001;fault_notice();assert(link_size==40&&link_output[4]==6&&link_output[7]==128);for(int i=8;i<36;i++)assert(link_output[i]==0);assert(l06_crc16(link_output+2,36)==((link_output[38]<<8)|link_output[39]));passed("fault_notice_is_not_a_frame_ack_or_identity");
 return 0;
}
