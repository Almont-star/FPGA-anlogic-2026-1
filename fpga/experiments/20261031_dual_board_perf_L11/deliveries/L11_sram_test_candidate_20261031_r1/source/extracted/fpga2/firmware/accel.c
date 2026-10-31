/* r13: CPU supplies layer descriptors; hardware executes every CNN operator.
 * Hardware-only execution. No native reference or software fallback is included.
 */
#include "accel.h"
#include "l11_profile.h"
#include <string.h>
#include <limits.h>
#define REG(i) (*(volatile uint32_t *)(uintptr_t)(0x20000100u+4u*(i)))
#define CACHE (*(volatile uint32_t *)(uintptr_t)0x20000010u)
#define HW (*(volatile uint32_t *)(uintptr_t)0x20000008u)
static uint32_t now(void){uint32_t x;__asm__ volatile("rdcycle %0":"=r"(x));return x;}
static uint32_t deadline_start,deadline_enabled;
void bf_accel_set_deadline(uint32_t start){deadline_start=start;deadline_enabled=1;}
void bf_accel_clear_deadline(void){deadline_enabled=0;}
static void fence(void){__asm__ volatile("fence iorw,iorw":::"memory");}
static int ddr(const void *p,uint32_t n){uintptr_t a=(uintptr_t)p;return a>=0x10000000u&&a<0x14000000u&&n<=0x14000000u-a;}
static uint32_t off(const void *p){return (uint32_t)(uintptr_t)p-0x10000000u;}
int bf_accel_sync(void){
 uint32_t t=now();fence();CACHE=1;fence();
 for(;;){uint32_t s=CACHE;if(s&4)return -1;if((s&2)&&!(s&1)){fence();return 0;}
  if((uint32_t)(now()-t)>100000000u||(deadline_enabled&&(uint32_t)(now()-deadline_start)>1400000000u))return -2;}
}
int bf_accel_capable(const Net *n){
 if(REG(0)!=0x42464131u||REG(8)!=16||!ddr(n,n->bytes))return -1;
 const Tensor *tt=(const void*)((const uint8_t*)n+n->tensors);
 const Op *oo=(const void*)((const uint8_t*)n+n->ops);
 for(uint32_t i=0;i<n->nops;i++){
  const Op *o=oo+i;const Tensor *a=tt+o->a,*d=tt+o->out;
  if(o->kind==OP_CONV){
   if(!(o->groups==1||(o->groups==a->c&&d->c==a->c)))return -2;
   uint32_t k=o->kh*o->kw*(a->c/o->groups);if(k>REG(9)||o->pt>7||o->pl>7)return -3;
   const int32_t *b=(const void*)((const uint8_t*)n+o->bias);
   for(uint32_t c=0;c<d->c;c++){int64_t v=b[c];if(v<0)v=-v;if(v+(int64_t)k*16384>INT32_MAX)return -4;}
  }else if(o->kind!=OP_ADD&&o->kind!=OP_CLIP)return -5;
 }return 0;
}
int bf_accel_net(const Net *n,int8_t *arena,const int8_t *input,BFProgress progress){
 /* MODEL_COMMIT already checks every op and bias. The immutable committed
  * model is invalidated on every MODEL_WRITE. Do not rescan all bias arrays
  * on every RUN; descriptor bounds/parameter bounds still run in RTL.
  */
 if(!ddr(arena,n->arena_bytes)||!ddr(n,n->bytes)||REG(0)!=0x42464131u||REG(8)!=16)return -100;
 uint32_t *m=l11_metrics,stamp=now(),read_start=REG(6),write_start=REG(7);
 const uint8_t *base=(const void*)n;const Tensor *tt=(const void*)(base+n->tensors);const Op *oo=(const void*)(base+n->ops);
 uint32_t count=tt[n->input].h*tt[n->input].w*tt[n->input].c;
 if(input!=arena+tt[n->input].offset)memcpy(arena+tt[n->input].offset,input,count);
 uint32_t copied=now();m[L11_COPY]+=copied-stamp;stamp=copied;
 /* Dirty CPU image/activation/model lines must reach DDR BEFORE the engine. */
 int sync_error=bf_accel_sync();m[L11_SYNC_PRE]+=now()-stamp;
 if(sync_error)return -101;
 for(uint32_t i=0;i<n->nops;i++){
  stamp=now();
  const Op *o=oo+i;const Tensor *a=tt+o->a,*d=tt+o->out;
  if(REG(2)&9)return -102;
  /* Keep the same 27 descriptor words and write order without a stack copy. */
  REG(16)=o->kind;REG(17)=off(arena+a->offset);
  REG(18)=o->kind==OP_ADD?off(arena+tt[o->b].offset):0;
  REG(19)=off(arena+d->offset);
  REG(20)=off(base+o->weights);REG(21)=off(base+o->bias);
  REG(22)=off(base+o->mult);REG(23)=off(base+o->shift);
  REG(24)=a->h;REG(25)=a->w;REG(26)=a->c;
  REG(27)=d->h;REG(28)=d->w;REG(29)=d->c;
  REG(30)=o->kh;REG(31)=o->kw;REG(32)=o->sh;REG(33)=o->sw;
  REG(34)=o->pt;REG(35)=o->pl;REG(36)=o->groups;
  REG(37)=(uint32_t)o->lo;REG(38)=(uint32_t)o->hi;
  REG(39)=(uint32_t)o->ma;REG(40)=(uint32_t)o->sa;
  REG(41)=(uint32_t)o->mb;REG(42)=(uint32_t)o->sb;
  fence();REG(1)=1;fence();uint32_t t=now();
  m[L11_CONFIG]+=t-stamp;
  for(;;){uint32_t s=REG(2);if(s&12){m[L11_WAIT]+=now()-t;return -103;}if((s&2)&&!(s&1))break;
   if((uint32_t)(now()-t)>1400000000u||(uint32_t)(now()-deadline_start)>1400000000u){m[L11_WAIT]+=now()-t;return -104;}}
  fence();m[L11_WAIT]+=now()-t;
  m[L11_HW_CYCLES]+=REG(4);m[L11_MACS]+=REG(5);
  m[L11_OPS]++;
  if(progress)progress(i+1);
 }
 /* Line counters are lifetime totals, unlike per-layer cycles and MACs. */
 m[L11_READ_LINES]=REG(6)-read_start;m[L11_WRITE_LINES]=REG(7)-write_start;
 /* CPU may now read the hardware heads/embedding; invalidate stale cache. */
 stamp=now();sync_error=bf_accel_sync();m[L11_SYNC_POST]+=now()-stamp;
 if(sync_error||(HW&2))return -105;
 return 0;
}
