#include "bface.h"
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
/* Symmetric round-to-nearest, ties away from zero; shifts must be [0,62]. */
int32_t bf_requant(int64_t v,int32_t m,int32_t s){
 if(s<0||s>62||m<0)return 0;
 int64_t p=v*(int64_t)m;
 uint64_t a=p<0?(uint64_t)(-(p+1))+1:(uint64_t)p;
 uint64_t q=s?(a+(1ull<<(s-1)))>>s:a;
 if(q>2147483647ull)return p<0?INT32_MIN:INT32_MAX;
 return p<0?-(int32_t)q:(int32_t)q;
}
uint64_t bf_isqrt(uint64_t x){
 uint64_t y=0,b=1ull<<62;while(b>x)b>>=2;
 while(b){if(x>=y+b){x-=y+b;y=(y>>1)+b;}else y>>=1;b>>=2;}return y;
}
static const Tensor *tensors(const Net *n){return (const Tensor *)((const uint8_t*)n+n->tensors);}
static const Op *ops(const Net *n){return (const Op *)((const uint8_t*)n+n->ops);}
static uint32_t elements(const Tensor *t){return t->h*t->w*t->c;}
static int8_t sat(int64_t x,int32_t lo,int32_t hi){return (int8_t)(x<lo?lo:(x>hi?hi:x));}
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
 h->ngallery>BF_MAX_GALLERY||h->ngallery<2||!range(h->gallery,h->ngallery*260,bytes)||h->tau_q15< -32767||h->tau_q15>32767||
 h->delta_q15<0||h->delta_q15>65534||h->face_tau_q15<=0||h->face_tau_q15>=32767||!range(h->det,64,bytes)||!range(h->id,64,bytes))return -2;
 if(net_validate((const Net*)((const uint8_t*)h+h->det),bytes-h->det)||net_validate((const Net*)((const uint8_t*)h+h->id),bytes-h->id))return -3;
 const Net *d=(const void*)((const uint8_t*)h+h->det),*id=(const void*)((const uint8_t*)h+h->id);
 const Tensor *dt=tensors(d),*it=tensors(id);
 if(d->nout!=3||id->nout!=1||dt[d->input].h!=192||dt[d->input].w!=192||dt[d->input].c!=3||
 it[id->input].h!=112||it[id->input].w!=112||it[id->input].c!=3||elements(it+id->outputs[0])!=128)return -4;
 const Tensor *f=dt+d->outputs[0],*b=dt+d->outputs[1],*k=dt+d->outputs[2];
 if(f->c!=1||b->c!=4||k->c!=10||f->h!=b->h||f->w!=b->w||f->h!=k->h||f->w!=k->w)return -5;
 const Gallery *g=(const void*)((const uint8_t*)h+h->gallery);uint32_t identities=0;
 for(uint32_t i=0;i<h->ngallery;i++){if(!g[i].identity||g[i].identity>31)return -6;identities|=1u<<g[i].identity;}
 if(!(identities&(identities-1)))return -7;
 return 0;
}
/* Prove the triangle bound ONCE per layer, never inside the MAC loop.
 * 128 covers every int8 byte, including -128. Large biases safely fall back
 * to the original int64 path; neither signed overflow nor wrap is allowed. */
static int conv_fits_i32(const Op *o,const Tensor *a,const Tensor *d,const int32_t *bias){
 uint32_t terms=o->kh*o->kw*(a->c/o->groups);
 int64_t products=(int64_t)terms*16384;
 for(uint32_t c=0;c<d->c;c++){
  int64_t b=bias[c];if(b<0)b=-b;
  if(b+products>INT32_MAX)return 0;
 }return 1;
}
static void conv_i32(const Op *o,const Tensor *a,const Tensor *d,const int8_t *x,
 const int8_t *w,const int32_t *bias,const int32_t *m,const int32_t *s,int8_t *out){
 uint32_t ci=a->c/o->groups,co=d->c/o->groups;
 /* Pointwise layers dominate MAC count. No kernel loops or per-MAC address
  * multiplication here; contiguous HWC input and OI weights are unchanged. */
 if(o->kh==1&&o->kw==1){
  for(uint32_t y=0;y<d->h;y++)for(uint32_t xx=0;xx<d->w;xx++){
   int32_t iy=(int32_t)(y*o->sh)-(int32_t)o->pt;
   int32_t ix=(int32_t)(xx*o->sw)-(int32_t)o->pl;
   int inside=iy>=0&&iy<(int32_t)a->h&&ix>=0&&ix<(int32_t)a->w;
   const int8_t *pixel=inside?x+((uint32_t)iy*a->w+(uint32_t)ix)*a->c:x;
   for(uint32_t c=0;c<d->c;c++){
    int32_t acc=bias[c];
    if(inside){
     const int8_t *xp=pixel+(o->groups==1?0:(c/co)*ci),*wp=w+c*ci;
     for(uint32_t k=0;k<ci;k++)acc+=(int32_t)xp[k]*(int32_t)wp[k];
    }
    *out++=sat(bf_requant(acc,m[c],s[c]),o->lo,o->hi);
   }
  }return;
 }
 /* Depthwise: eliminate group division and the one-element channel loop. */
 if(o->groups==a->c&&d->c==a->c){
  uint32_t kernel=o->kh*o->kw;
  for(uint32_t y=0;y<d->h;y++)for(uint32_t xx=0;xx<d->w;xx++)for(uint32_t c=0;c<d->c;c++){
   int32_t acc=bias[c];
   for(uint32_t ky=0;ky<o->kh;ky++){
    int32_t iy=(int32_t)(y*o->sh+ky)-(int32_t)o->pt;if(iy<0||iy>=(int32_t)a->h)continue;
    for(uint32_t kx=0;kx<o->kw;kx++){
     int32_t ix=(int32_t)(xx*o->sw+kx)-(int32_t)o->pl;if(ix<0||ix>=(int32_t)a->w)continue;
     acc+=(int32_t)x[((uint32_t)iy*a->w+(uint32_t)ix)*a->c+c]*(int32_t)w[c*kernel+ky*o->kw+kx];
    }
   }
   *out++=sat(bf_requant(acc,m[c],s[c]),o->lo,o->hi);
  }return;
 }
 for(uint32_t y=0;y<d->h;y++)for(uint32_t xx=0;xx<d->w;xx++)for(uint32_t c=0;c<d->c;c++){
  int32_t acc=bias[c];uint32_t group=o->groups==1?0:c/co;
  for(uint32_t ky=0;ky<o->kh;ky++){
   int32_t iy=(int32_t)(y*o->sh+ky)-(int32_t)o->pt;if(iy<0||iy>=(int32_t)a->h)continue;
   for(uint32_t kx=0;kx<o->kw;kx++){
    int32_t ix=(int32_t)(xx*o->sw+kx)-(int32_t)o->pl;if(ix<0||ix>=(int32_t)a->w)continue;
    const int8_t *xp=x+((uint32_t)iy*a->w+(uint32_t)ix)*a->c+group*ci;
    const int8_t *wp=w+((c*o->kh+ky)*o->kw+kx)*ci;
    for(uint32_t k=0;k<ci;k++)acc+=(int32_t)xp[k]*(int32_t)wp[k];
   }
  }
  *out++=sat(bf_requant(acc,m[c],s[c]),o->lo,o->hi);
 }
}
int bf_net(const Net *n,int8_t *arena,const int8_t *input,BFProgress progress){
 const Tensor *tt=tensors(n);const Op *oo=ops(n);const uint8_t *base=(const void*)n;
 if(input!=arena+tt[n->input].offset)memcpy(arena+tt[n->input].offset,input,elements(tt+n->input));
 for(uint32_t i=0;i<n->nops;i++){
  const Op *o=oo+i;const Tensor *a=tt+o->a,*d=tt+o->out;
  const int8_t *x=arena+a->offset;int8_t *out=arena+d->offset;
  if(o->kind==OP_CONV){
   const int8_t *w=(const void*)(base+o->weights);const int32_t *bias=(const void*)(base+o->bias),*m=(const void*)(base+o->mult),*s=(const void*)(base+o->shift);
   if(conv_fits_i32(o,a,d,bias)){
    conv_i32(o,a,d,x,w,bias,m,s,out);
    if(progress)progress(i+1);
    continue;
   }
   uint32_t ci=a->c/o->groups,co=d->c/o->groups;
   for(uint32_t y=0;y<d->h;y++)for(uint32_t xx=0;xx<d->w;xx++)for(uint32_t c=0;c<d->c;c++){
    int64_t acc=bias[c];uint32_t group=c/co;
    for(uint32_t ky=0;ky<o->kh;ky++){
     int32_t iy=(int32_t)(y*o->sh+ky)-(int32_t)o->pt;if(iy<0||iy>=(int32_t)a->h)continue;
     for(uint32_t kx=0;kx<o->kw;kx++){
      int32_t ix=(int32_t)(xx*o->sw+kx)-(int32_t)o->pl;if(ix<0||ix>=(int32_t)a->w)continue;
      const int8_t *xp=x+((uint32_t)iy*a->w+(uint32_t)ix)*a->c+group*ci;
      const int8_t *wp=w+((c*o->kh+ky)*o->kw+kx)*ci;
      for(uint32_t k=0;k<ci;k++)acc+=(int32_t)xp[k]*(int32_t)wp[k];
     }
    }
    out[(y*d->w+xx)*d->c+c]=sat(bf_requant(acc,m[c],s[c]),o->lo,o->hi);
   }
  }else if(o->kind==OP_ADD){const int8_t *b=arena+tt[o->b].offset;for(uint32_t k=0;k<elements(d);k++)
   out[k]=sat((int64_t)bf_requant(x[k],o->ma,o->sa)+bf_requant(b[k],o->mb,o->sb),o->lo,o->hi);
  }else if(o->kind==OP_CLIP){for(uint32_t k=0;k<elements(d);k++)out[k]=sat(bf_requant(x[k],o->ma,o->sa),o->lo,o->hi);
  }else return -1;
  if(progress)progress(i+1);
 }return 0;
}
int bf_embedding_q15(const Net *n,const int8_t *arena,int16_t out[128]){
 const Tensor *t=tensors(n)+n->outputs[0];const int8_t *v=arena+t->offset;
 uint64_t norm2=0;for(int i=0;i<128;i++)norm2+=(int32_t)v[i]*(int32_t)v[i];
 uint64_t norm=bf_isqrt(norm2<<30);if(!norm)return -1;
 for(int i=0;i<128;i++){int64_t x=(int64_t)v[i]*32767*32768;out[i]=(int16_t)(x/(int64_t)norm);}return 0;
}
