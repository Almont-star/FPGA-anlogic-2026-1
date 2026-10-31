#include "bface.h"
#include "l08_profile.h"
#include "l11_profile.h"
#include "sigmoid_lut.h"
#include <string.h>

static const Tensor *ts(const Net *n){return (const void*)((const uint8_t*)n+n->tensors);}
/* All callers pass an unsigned RGB byte; this preserves the old rounding. */
static int8_t qpixel(int32_t x){return (int8_t)(x-127-(x>>7));}
static int32_t sigmoid(int32_t q16){
 if(q16<=-524288)return bf_sigmoid[0];
 if(q16>=524288)return bf_sigmoid[256];
 uint32_t t=(uint32_t)(q16+524288),i=t>>12,f=t&4095;
 return bf_sigmoid[i]+(((int32_t)bf_sigmoid[i+1]-bf_sigmoid[i])*(int32_t)f+2048)/4096;
}
static int32_t real_q16(int8_t q,int32_t scale){return (int32_t)(((int64_t)q*scale)/256);}
static uint8_t gray(const uint8_t *p){return (uint8_t)((77u*p[0]+150u*p[1]+29u*p[2]+128u)>>8);}
static void gray_row(const uint8_t *src,uint8_t *dst){
 for(uint32_t x=0;x<112;x++)dst[x]=gray(src+3*x);
}
static uint32_t quality(const uint8_t *face,const BFHeader *h,uint32_t valid){
 uint32_t dark=0,bright=0;int32_t sum=0;uint64_t sq=0;const int n=112*112;
 uint8_t rows[3][112];
 gray_row(face,rows[0]);gray_row(face+112*3,rows[1]);
 uint8_t *up=rows[1],*cur=rows[0],*down=rows[1];
 for(int y=0;y<112;y++){
  for(int x=0;x<112;x++){
   int v=cur[x];dark+=v<=5;bright+=v>=250;
   int xl=x?x-1:1,xr=x<111?x+1:110;
   int lap=cur[xl]+cur[xr]+up[x]+down[x]-4*v;
   sum+=lap;sq+=(uint64_t)(lap*lap);
  }
  uint8_t *spare=y?up:rows[2];up=cur;cur=down;
  if(y<110){gray_row(face+(y+2)*112*3,spare);down=spare;}
  else down=up;
 }
 /* 12544*1020 fits int32; validated Q15 thresholds times n fit uint32. */
 uint32_t flags=0;if(valid<((uint32_t)n*3+4)/5)flags|=1;
 if(dark*32767u>h->max_dark_q15*(uint32_t)n)flags|=2;
 if(bright*32767u>h->max_bright_q15*(uint32_t)n)flags|=4;
 uint64_t variance=(sq*n-(uint64_t)((int64_t)sum*sum))/((uint64_t)n*n);
 if(variance<h->min_lap)flags|=8;
 return flags;
}
#if defined(L06_NATIVE_ORACLE)
uint32_t l11_quality_probe(const uint8_t *face,const BFHeader *h,uint32_t valid){return quality(face,h,valid);}
#endif
static int run_input(const void *bundle,const uint8_t *wire,const uint8_t *rgb,int8_t *arena,uint8_t *scratch,BFResult *r,BFProgress progress,uint32_t image_crc){
 const BFHeader *h=bundle;const uint8_t *base=bundle;memset(r,0,sizeof(*r));r->word[0]=BF_MAGIC;r->word[1]=BF_SYSTEM_ERROR;r->word[2]=~0u;r->word[26]=h->crc;
 /* Caller must own an immutable, successfully IMAGE_COMMIT'ed frame.
  * The public bf_run wrapper below still computes CRC for offline callers. */
 r->word[23]=image_crc;
 const Net *det=(const void*)(base+h->det),*id=(const void*)(base+h->id);const Tensor *tt=ts(det);
 int8_t *input=arena+tt[det->input].offset;
 uint32_t stamp=l08_tick();
 if(wire && L08_FUSED_PREPROCESS)l08_detector_input(wire,input);
 else l08_detector_reference(rgb,input);
 l08_pending[9]+=l08_tick()-stamp;stamp=l08_tick();
 l11_metrics=l11_pending;
 int net_error=bf_net(det,arena,input,progress);
 l08_pending[10]=l08_tick()-stamp;stamp=l08_tick();
 if(net_error){r->word[24]=10;return -1;}
 const Tensor *ft=tt+det->outputs[0],*bt=tt+det->outputs[1],*kt=tt+det->outputs[2];
 const int8_t *f=arena+ft->offset,*box=arena+bt->offset,*kps=arena+kt->offset;uint32_t best=0;
 r->word[27]=bf_crc32(f,ft->h*ft->w*ft->c);
 r->word[28]=bf_crc32(box,bt->h*bt->w*bt->c);
 r->word[29]=bf_crc32(kps,kt->h*kt->w*kt->c);
 for(uint32_t i=1;i<ft->h*ft->w;i++)if(f[i]>f[best])best=i;
 int32_t score=sigmoid(real_q16(f[best],ft->scale_q24));r->word[4]=(uint32_t)score;
 r->word[1]=BF_NO_FACE;r->word[2]=0;
 if(score<h->face_tau_q15){l08_pending[11]=l08_tick()-stamp;return 0;}
 int32_t cx=(int32_t)(best%ft->w)*65536/(int32_t)ft->w,cy=(int32_t)(best/ft->w)*65536/(int32_t)ft->h;
 int32_t b[4],lm[10];uint32_t flags=0;
 for(int i=0;i<4;i++){int32_t d=real_q16(box[best*4+i],bt->scale_q24);if(d<0)d=0;d+=66;b[i]=(i&1?cy:cx)+(i<2?-d:d);r->word[5+i]=(uint32_t)((int64_t)b[i]*384/65536);}
 for(int i=0;i<10;i++){lm[i]=(i&1?cy:cx)+(int32_t)((int64_t)sigmoid(real_q16(kps[best*10+i],kt->scale_q24))*65536/32767)-32768;
  r->word[9+i]=(uint32_t)((int64_t)lm[i]*384/65536);}
 if(b[0]<0||b[1]<0||b[2]>65536||b[3]>65536||b[2]<=b[0]||b[3]<=b[1])flags|=16;
 if((int64_t)(b[2]-b[0])*384<(int64_t)h->min_face*65536||(int64_t)(b[3]-b[1])*384<(int64_t)h->min_face*65536)flags|=64;
 /* A detected face outside the actual central crop must not label another
  * region. In the letterbox both crop axes span 23/80 .. 57/80. */
 if(wire){
  int64_t bx=(int64_t)b[0]+b[2],by=(int64_t)b[1]+b[3];
  if(bx*40<23ll*65536||bx*40>=57ll*65536||by*40<23ll*65536||by*40>=57ll*65536)flags|=256;
 }
 /* Keypoints remain available in diagnostics; fixed-ROI identity does not
  * use eye distance or alignment geometry as a quality gate. */
 if(wire)l07_fixed_roi(wire,scratch);else l07_fixed_roi384(rgb,scratch);
 flags|=quality(scratch,h,112u*112u);r->word[25]=flags;
 r->word[30]=bf_crc32(scratch,112*112*3);
 if(flags){l08_pending[11]=l08_tick()-stamp;r->word[1]=BF_QUALITY;return 0;}
 tt=ts(id);input=arena+tt[id->input].offset;for(int i=0;i<112*112*3;i++)input[i]=qpixel(scratch[i]);
 l08_pending[11]=l08_tick()-stamp;stamp=l08_tick();
 l11_metrics=l11_pending+10;
 net_error=bf_net(id,arena,input,progress);l08_pending[12]=l08_tick()-stamp;stamp=l08_tick();
 if(net_error){r->word[1]=BF_SYSTEM_ERROR;r->word[2]=~0u;r->word[24]=11;return -1;}
 int16_t embedding[128];if(bf_embedding_q15(id,arena,embedding)){r->word[1]=BF_SYSTEM_ERROR;r->word[2]=~0u;r->word[24]=12;return -1;}
 r->word[31]=bf_crc32(embedding,128*2);
 l08_pending[13]=l08_tick()-stamp;stamp=l08_tick();
 int32_t scores[32];for(int i=0;i<32;i++)scores[i]=-32768;
 const Gallery *g=(const void*)(base+h->gallery);
 for(uint32_t i=0;i<h->ngallery;i++){
  int64_t dot=0;for(int j=0;j<128;j++)dot+=(int32_t)embedding[j]*g[i].vector[j];int32_t s=(int32_t)(dot/32767);
  if(s>scores[g[i].identity])scores[g[i].identity]=s;
 }
 int who=0;int32_t top=-32768,second=-32768;
 for(int i=1;i<32;i++){if(scores[i]>top){second=top;top=scores[i];who=i;}else if(scores[i]>second)second=scores[i];}
 r->word[19]=(uint32_t)top;r->word[20]=(uint32_t)(top-second);r->word[1]=BF_UNKNOWN;r->word[2]=1;
 if(top>=h->tau_q15&&top-second>=h->delta_q15){r->word[1]=BF_REGISTERED;r->word[3]=(uint32_t)who;r->word[2]=(h->warning_mask>>who)&1u;}
 l08_pending[14]=l08_tick()-stamp;
 return 0;
}
int bf_run_wire_verified(const void *bundle,const uint8_t *wire,const uint8_t *rgb,int8_t *arena,uint8_t *scratch,BFResult *r,BFProgress progress,uint32_t image_crc){
 return run_input(bundle,wire,rgb,arena,scratch,r,progress,image_crc);
}
int bf_run_verified(const void *bundle,const uint8_t *rgb,int8_t *arena,uint8_t *scratch,BFResult *r,BFProgress progress,uint32_t image_crc){
 return run_input(bundle,0,rgb,arena,scratch,r,progress,image_crc);
}
int bf_run(const void *bundle,const uint8_t *rgb,int8_t *arena,uint8_t *scratch,BFResult *r,BFProgress progress){
 return bf_run_verified(bundle,rgb,arena,scratch,r,progress,bf_crc32(rgb,384*384*3));
}
