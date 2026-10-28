/* Controlled CNN stub ONLY for pipeline branch tests. Not an inference backend. */
#include "../firmware/bface.h"
#include <assert.h>
#include <stdio.h>
#include <string.h>
static int calls=0,fail=0,zero=0,verify_pixels=0;
int bf_net(const Net *n,int8_t *arena,const int8_t *input,BFProgress p){
 (void)n;(void)p;calls++;
 if(verify_pixels)for(int i=0;i<112*112*3;i++){
  int x=i%256,a=x*254-32385,q=a<0?-((-a+127)/255):(a+127)/255;
  assert(input[i]==q);
 }
 if(fail)return -103;
 memset(arena+112*112*3,0,128);if(!zero)arena[112*112*3]=100;return 0;
}
int main(void){
 static uint8_t bundle[2048],rgb[112*112*3],scratch[112*112*3];static int8_t arena[112*112*3+128];BFResult r;
 BFHeader *h=(void*)bundle;h->id=128;h->gallery=512;h->ngallery=4;h->warning_mask=1u<<2;h->crc=123;
 h->tau_q15=32767;h->delta_q15=1;h->max_dark_q15=32767;h->max_bright_q15=32767;
 Net *n=(void*)(bundle+128);n->tensors=64;n->input=0;n->outputs[0]=1;
 Tensor *t=(void*)((uint8_t*)n+64);t[0].h=112;t[0].w=112;t[0].c=3;t[1].offset=112*112*3;t[1].h=t[1].w=1;t[1].c=128;
 Gallery *g=(void*)(bundle+512);g[0].identity=2;g[0].vector[0]=32767;g[1]=g[0];g[2].identity=1;g[2].vector[1]=32767;g[3].identity=3;g[3].vector[0]=-32767;
 for(int i=0;i<112*112*3;i++)rgb[i]=(uint8_t)i;verify_pixels=1;
 assert(!bf_run(bundle,rgb,arena,scratch,&r,0));assert(calls==1&&r.word[1]==BF_REGISTERED&&r.word[2]==1&&r.word[3]==2);
 assert((int32_t)r.word[19]==32767&&r.word[20]==32767); /* same-ID duplicate is NOT second identity */
 assert(r.word[4]==0&&r.word[27]==0&&r.word[28]==0&&r.word[29]==0&&r.word[30]==r.word[23]);
 h->delta_q15=32768;assert(!bf_run(bundle,rgb,arena,scratch,&r,0));assert(r.word[1]==BF_UNKNOWN&&!r.word[2]&&!r.word[3]);
 h->delta_q15=1;h->warning_mask=0;assert(!bf_run(bundle,rgb,arena,scratch,&r,0));assert(r.word[1]==BF_REGISTERED&&!r.word[2]);
 fail=1;assert(bf_run(bundle,rgb,arena,scratch,&r,0));assert(r.word[1]==BF_SYSTEM_ERROR&&r.word[2]==~0u&&r.word[24]==11);fail=0;
 zero=1;assert(bf_run(bundle,rgb,arena,scratch,&r,0));assert(r.word[1]==BF_SYSTEM_ERROR&&r.word[2]==~0u&&r.word[24]==12);zero=0;
 verify_pixels=0;h->max_dark_q15=h->max_bright_q15=31129;int before=calls;
 memset(rgb,0,sizeof(rgb));assert(!bf_run(bundle,rgb,arena,scratch,&r,0));assert(r.word[1]==BF_QUALITY&&r.word[25]==2&&!r.word[2]&&calls==before);
 memset(rgb,255,sizeof(rgb));assert(!bf_run(bundle,rgb,arena,scratch,&r,0));assert(r.word[1]==BF_QUALITY&&r.word[25]==4&&calls==before);
 puts("FIXED_PIPELINE_UNIT_PASS pixels256 matching margin exposure errors no_detector");return 0;
}
