#include "bface.h"
#include <limits.h>
#include <string.h>
int32_t bf_requant(int64_t v,int32_t m,int32_t s){
 if(s<0||s>62||m<0)return 0;
 int64_t p=v*(int64_t)m;
 uint64_t a=p<0?(uint64_t)(-(p+1))+1:(uint64_t)p;
 uint64_t q=s?(a+(1ull<<(s-1)))>>s:a;
 if(q>2147483647ull)return p<0?INT32_MIN:INT32_MAX;
 return p<0?-(int32_t)q:(int32_t)q;
}
static const Tensor *tensors(const Net *n){return (const Tensor *)((const uint8_t*)n+n->tensors);}
static const Op *ops(const Net *n){return (const Op *)((const uint8_t*)n+n->ops);}
static uint32_t elements(const Tensor *t){return t->h*t->w*t->c;}
static int8_t sat(int64_t x,int32_t lo,int32_t hi){return (int8_t)(x<lo?lo:(x>hi?hi:x));}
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
int bf_accel_net(const Net *n,int8_t *arena,const int8_t *input,BFProgress progress){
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
