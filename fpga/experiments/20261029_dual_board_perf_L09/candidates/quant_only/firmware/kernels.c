#include "bface.h"
#include "accel.h"
#include <limits.h>
#include <string.h>

uint32_t bf_crc_update(uint32_t c,uint8_t b){
 static const uint32_t tab[16]={0,0x1db71064,0x3b6e20c8,0x26d930ac,
  0x76dc4190,0x6b6b51f4,0x4db26158,0x5005713c,0xedb88320,0xf00f9344,
  0xd6d6a3e8,0xcb61b38c,0x9b64c2b0,0x86d3d2d4,0xa00ae278,0xbdbdf21c};
 c^=b;c=(c>>4)^tab[c&15];return (c>>4)^tab[c&15];
}
uint32_t bf_crc32(const void *ptr,uint32_t n){
 const uint8_t *p=ptr;uint32_t c=~0u;
 while(n--)c=bf_crc_update(c,*p++);
 return ~c;
}
uint32_t bf_bundle_crc32(const void *ptr,uint32_t n){
 const uint8_t *p=ptr;uint32_t c=~0u;
 for(uint32_t i=0;i<n;i++)if(i<12||i>=16)c=bf_crc_update(c,p[i]);
 return ~c;
}
uint64_t bf_isqrt(uint64_t x){
 uint64_t y=0,b=1ull<<62;while(b>x)b>>=2;
 while(b){if(x>=y+b){x-=y+b;y=(y>>1)+b;}else y>>=1;b>>=2;}return y;
}
static const Tensor *tensors(const Net *n){return (const Tensor *)((const uint8_t*)n+n->tensors);}
static const Op *ops(const Net *n){return (const Op *)((const uint8_t*)n+n->ops);}
static uint32_t elements(const Tensor *t){return t->h*t->w*t->c;}
static int range(uint32_t off,uint32_t count,uint32_t limit){return off<=limit&&count<=limit-off;}
static int net_validate(const Net *n,uint32_t limit){
 if(limit<64||n->magic!=NET_MAGIC||n->bytes>limit||n->bytes<64||!n->nops||n->nops>BF_MAX_OPS||
 !n->ntensors||n->ntensors>BF_MAX_TENSORS||n->input>=n->ntensors||!n->nout||n->nout>3||
 n->arena_bytes>BF_MAX_ARENA||!range(n->tensors,n->ntensors*32,n->bytes)||!range(n->ops,n->nops*128,n->bytes))return -1;
 const Tensor *tt=tensors(n);const Op *oo=ops(n);
 for(uint32_t i=0;i<n->ntensors;i++){
  const Tensor *t=tt+i;
  if(!t->h||!t->w||!t->c||t->h>192||t->w>192||t->c>1024||t->scale_q24<=0||!range(t->offset,elements(t),n->arena_bytes))return -2;
 }
 for(uint32_t i=0;i<n->nout;i++)if(n->outputs[i]>=n->ntensors)return -3;
 for(uint32_t i=0;i<n->nops;i++){
  const Op *o=oo+i;
  if(o->a>=n->ntensors||o->out>=n->ntensors||o->lo< -127||o->hi>127||o->lo>o->hi)return -4;
  const Tensor *a=tt+o->a,*d=tt+o->out;
  if(o->kind==OP_CONV){
   if(!o->groups||a->c%o->groups||d->c%o->groups||!o->kh||!o->kw||o->kh>7||o->kw>7||!o->sh||!o->sw||o->sh>2||o->sw>2||
   !range(o->weights,d->c*o->kh*o->kw*(a->c/o->groups),n->bytes)||!range(o->bias,d->c*4,n->bytes)||
   !range(o->mult,d->c*4,n->bytes)||!range(o->shift,d->c*4,n->bytes))return -5;
   const int32_t *m=(const void*)((const uint8_t*)n+o->mult),*s=(const void*)((const uint8_t*)n+o->shift);
   for(uint32_t c=0;c<d->c;c++)if(m[c]<0||s[c]<0||s[c]>62)return -6;
  }else if(o->kind==OP_ADD){
   if(o->b>=n->ntensors||elements(tt+o->b)!=elements(a)||elements(d)!=elements(a)||o->ma<0||o->mb<0||o->sa<0||o->sa>62||o->sb<0||o->sb>62)return -7;
  }else if(o->kind==OP_CLIP){
   if(elements(d)!=elements(a)||o->ma<0||o->sa<0||o->sa>62)return -8;
  }else return -9;
 }return 0;
}
int bf_validate(const void *bundle,uint32_t bytes){
 if(bytes<128||bytes>BF_MAX_BUNDLE)return -1;
 const BFHeader *h=bundle;
 if(h->magic!=BF_MAGIC||h->version!=BF_VERSION||h->bytes!=bytes||h->crc!=bf_bundle_crc32(h,bytes)||
 h->ngallery>BF_MAX_GALLERY||h->ngallery<3||!range(h->gallery,h->ngallery*260,bytes)||h->tau_q15< -32767||h->tau_q15>32767||
 h->delta_q15<0||h->delta_q15>65534||!range(h->id,64,bytes))return -2;
 if(h->flags!=BF_FIXED_FLAG||h->reserved[0]!=1||h->warning_mask!=12||h->max_dark_q15>32767||h->max_bright_q15>32767||
    (h->det&3)||(h->id&3)||(h->gallery&3)||h->det<128||h->id<128||h->gallery<128||!range(h->det,64,bytes)||
    h->face_tau_q15<0||h->face_tau_q15>32767||h->min_face>384||h->min_eye>384)return -2;
 for(uint32_t i=1;i<14;i++)if(h->reserved[i])return -2;
 if(net_validate((const Net*)((const uint8_t*)h+h->det),bytes-h->det)||net_validate((const Net*)((const uint8_t*)h+h->id),bytes-h->id))return -3;
 /* ABI5 embeds the complete ABI3 source package, with its own CRC and policy. */
 if(h->id<256u)return -8;
 uint32_t nested=h->id-128u;const BFHeader *source=(const void*)((const uint8_t*)h+nested);
 if(!range(nested,128u,bytes)||source->magic!=BF_MAGIC||source->version!=3u||source->bytes!=bytes-nested||
    source->crc!=bf_bundle_crc32(source,source->bytes)||source->det||source->id!=128u||source->flags!=1u||
    source->reserved[0]!=1u||source->gallery!=h->gallery-nested||source->ngallery!=h->ngallery||h->ngallery!=12u||
    source->warning_mask!=h->warning_mask||source->tau_q15!=h->tau_q15||source->delta_q15!=h->delta_q15||
    source->max_dark_q15!=h->max_dark_q15||source->max_bright_q15!=h->max_bright_q15||
    h->tau_q15!=19660||h->delta_q15!=1638||h->max_dark_q15!=31129u||h->max_bright_q15!=31129u||
    h->gallery+h->ngallery*260u!=bytes)return -8;
 for(uint32_t i=1;i<14;i++)if(source->reserved[i])return -8;
 const Net *det=(const void*)((const uint8_t*)h+h->det),*id=(const void*)((const uint8_t*)h+h->id);
 if(h->det!=128u||h->det+det->bytes!=nested||h->id+id->bytes!=h->gallery)return -8;
 const Tensor *dt=tensors(det),*it=tensors(id);
 if(det->nout!=3||dt[det->input].h!=192||dt[det->input].w!=192||dt[det->input].c!=3||
    dt[det->outputs[0]].c!=1||dt[det->outputs[1]].c!=4||dt[det->outputs[2]].c!=10||
    dt[det->outputs[0]].h!=dt[det->outputs[1]].h||dt[det->outputs[0]].w!=dt[det->outputs[1]].w||
    dt[det->outputs[0]].h!=dt[det->outputs[2]].h||dt[det->outputs[0]].w!=dt[det->outputs[2]].w||
    id->nout!=1||it[id->input].h!=112||it[id->input].w!=112||it[id->input].c!=3||elements(it+id->outputs[0])!=128||
    h->id<h->det+det->bytes||h->gallery<h->id+id->bytes)return -4;
 const Gallery *g=(const void*)((const uint8_t*)h+h->gallery);uint32_t identities=0;
 for(uint32_t i=0;i<h->ngallery;i++){if(!g[i].identity||g[i].identity>3)return -6;identities|=1u<<g[i].identity;}
 if(identities!=14)return -7;
 return 0;
}
/* Hardware-only network execution. There is deliberately no CPU CNN fallback. */
int bf_net(const Net *n,int8_t *arena,const int8_t *input,BFProgress progress){
 return bf_accel_net(n,arena,input,progress);
}
int bf_embedding_q15(const Net *n,const int8_t *arena,int16_t out[128]){
 const Tensor *t=tensors(n)+n->outputs[0];const int8_t *v=arena+t->offset;
 uint64_t norm2=0;for(int i=0;i<128;i++)norm2+=(int32_t)v[i]*(int32_t)v[i];
 uint64_t norm=bf_isqrt(norm2<<30);if(!norm)return -1;
 for(int i=0;i<128;i++){int64_t x=(int64_t)v[i]*32767*32768;out[i]=(int16_t)(x/(int64_t)norm);}return 0;
}
