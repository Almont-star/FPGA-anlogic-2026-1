#include "bface.h"
#include "sigmoid_lut.h"
#include <string.h>

static const Tensor *ts(const Net *n){return (const void*)((const uint8_t*)n+n->tensors);}
static int8_t qpixel(int32_t x){int32_t a=x*254-32385;return (int8_t)(a<0?-((-a+127)/255):(a+127)/255);}
static int32_t sigmoid(int32_t q16){
 if(q16<=-524288)return bf_sigmoid[0];
 if(q16>=524288)return bf_sigmoid[256];
 uint32_t t=(uint32_t)(q16+524288),i=t>>12,f=t&4095;
 return bf_sigmoid[i]+(((int32_t)bf_sigmoid[i+1]-bf_sigmoid[i])*(int32_t)f+2048)/4096;
}
static int32_t real_q16(int8_t q,int32_t scale){return (int32_t)(((int64_t)q*scale)/256);}
static uint8_t gray(const uint8_t *p){return (uint8_t)((77u*p[0]+150u*p[1]+29u*p[2]+128u)>>8);}
static uint8_t pixel(const uint8_t *rgb,int32_t x,int32_t y,int c){return x<0||y<0||x>=384||y>=384?0:rgb[(y*384+x)*3+c];}
static uint32_t align_rgb(const uint8_t *rgb,const int32_t lm_q16[10],uint8_t *out){
 /* Solve source -> canonical least-squares similarity then invert it.
    Source points Q4 pixels, canonical Q8 pixels; avoids floating point/SVD. */
 static const int32_t u[5]={9803,18824,14342,10637,18107};
 static const int32_t v[5]={13234,13184,18365,23646,23604};
 int32_t x[5],y[5];int64_t sx=0,sy=0,su=0,sv=0;
 for(int i=0;i<5;i++){x[i]=(int32_t)(((int64_t)lm_q16[2*i]*384)>>12);y[i]=(int32_t)(((int64_t)lm_q16[2*i+1]*384)>>12);sx+=x[i];sy+=y[i];su+=u[i];sv+=v[i];}
 int64_t an=0,bn=0,den=0;
 for(int i=0;i<5;i++){int64_t dx=5*x[i]-sx,dy=5*y[i]-sy,du=5*u[i]-su,dv=5*v[i]-sv;an+=dx*du+dy*dv;bn+=dx*dv-dy*du;den+=dx*dx+dy*dy;}
 if(den<256){memset(out,0,112*112*3);return 0;}
 int64_t a=an*4096/den,b=bn*4096/den,ab=a*a+b*b;
 if(ab<64||a>1048576||a< -1048576||b>1048576||b< -1048576){memset(out,0,112*112*3);return 0;}
 int64_t mx=sx*4096/5,my=sy*4096/5,mu=su*256/5,mv=sv*256/5;uint32_t valid=0;
 for(int py=0;py<112;py++)for(int px=0;px<112;px++){
  int64_t du=px*65536ll-mu,dv=py*65536ll-mv;
  int64_t qx=mx+(a*du+b*dv)*65536/ab,qy=my+(-b*du+a*dv)*65536/ab;
  if(qx< -65536||qy< -65536||qx>=384ll*65536||qy>=384ll*65536){for(int c=0;c<3;c++)out[(py*112+px)*3+c]=0;continue;}
  int32_t ix=(int32_t)qx>>16,iy=(int32_t)qy>>16;uint32_t fx=(uint32_t)qx&65535,fy=(uint32_t)qy&65535;
  if(ix>=0&&iy>=0&&ix<383&&iy<383)valid++;
  for(int c=0;c<3;c++){
   uint64_t t0=(uint64_t)pixel(rgb,ix,iy,c)*(65536-fx)+(uint64_t)pixel(rgb,ix+1,iy,c)*fx;
   uint64_t t1=(uint64_t)pixel(rgb,ix,iy+1,c)*(65536-fx)+(uint64_t)pixel(rgb,ix+1,iy+1,c)*fx;
   out[(py*112+px)*3+c]=(uint8_t)((t0*(65536-fy)+t1*fy+(1ull<<31))>>32);
  }
 }return valid;
}
static uint32_t quality(const uint8_t *face,const BFHeader *h,uint32_t valid){
 uint32_t dark=0,bright=0;int64_t sum=0;uint64_t sq=0;const int n=112*112;
 for(int y=0;y<112;y++)for(int x=0;x<112;x++){
  int v=gray(face+3*(y*112+x));dark+=v<=5;bright+=v>=250;
  int xl=x?x-1:1,xr=x<111?x+1:110,yu=y?y-1:1,yd=y<111?y+1:110;
  int lap=gray(face+3*(y*112+xl))+gray(face+3*(y*112+xr))+gray(face+3*(yu*112+x))+gray(face+3*(yd*112+x))-4*v;
  sum+=lap;sq+=(uint64_t)(lap*lap);
 }
 uint32_t flags=0;if((uint64_t)valid*5<(uint64_t)n*3)flags|=1;
 if((uint64_t)dark*32767>(uint64_t)h->max_dark_q15*n)flags|=2;
 if((uint64_t)bright*32767>(uint64_t)h->max_bright_q15*n)flags|=4;
 uint64_t variance=(sq*n-(uint64_t)(sum*sum))/((uint64_t)n*n);
 if(variance<h->min_lap)flags|=8;
 return flags;
}
int bf_run_verified(const void *bundle,const uint8_t *rgb,int8_t *arena,uint8_t *scratch,BFResult *r,BFProgress progress,uint32_t image_crc){
 const BFHeader *h=bundle;const uint8_t *base=bundle;memset(r,0,sizeof(*r));r->word[0]=BF_MAGIC;r->word[1]=BF_SYSTEM_ERROR;r->word[2]=~0u;r->word[26]=h->crc;
 /* Caller must own an immutable, successfully IMAGE_COMMIT'ed frame.
  * The public bf_run wrapper below still computes CRC for offline callers. */
 r->word[23]=image_crc;
 const Net *det=(const void*)(base+h->det),*id=(const void*)(base+h->id);const Tensor *tt=ts(det);
 int8_t *input=arena+tt[det->input].offset;
 /* 384 -> 192 uses exact rounded 2x2 box average; calibrated the same way. */
 for(int y=0;y<192;y++)for(int x=0;x<192;x++)for(int c=0;c<3;c++){
  int p=((2*y)*384+2*x)*3+c;int value=(rgb[p]+rgb[p+3]+rgb[p+384*3]+rgb[p+384*3+3]+2)/4;
  input[(y*192+x)*3+c]=qpixel(value);
 }
 if(bf_net(det,arena,input,progress)){r->word[24]=10;return -1;}
 const Tensor *ft=tt+det->outputs[0],*bt=tt+det->outputs[1],*kt=tt+det->outputs[2];
 const int8_t *f=arena+ft->offset,*box=arena+bt->offset,*kps=arena+kt->offset;uint32_t best=0;
 r->word[27]=bf_crc32(f,ft->h*ft->w*ft->c);
 r->word[28]=bf_crc32(box,bt->h*bt->w*bt->c);
 r->word[29]=bf_crc32(kps,kt->h*kt->w*kt->c);
 for(uint32_t i=1;i<ft->h*ft->w;i++)if(f[i]>f[best])best=i;
 int32_t score=sigmoid(real_q16(f[best],ft->scale_q24));r->word[4]=(uint32_t)score;
 r->word[1]=BF_NO_FACE;r->word[2]=0;
 if(score<h->face_tau_q15)return 0;
 int32_t cx=(int32_t)(best%ft->w)*65536/(int32_t)ft->w,cy=(int32_t)(best/ft->w)*65536/(int32_t)ft->h;
 int32_t b[4],lm[10];uint32_t flags=0;
 for(int i=0;i<4;i++){int32_t d=real_q16(box[best*4+i],bt->scale_q24);if(d<0)d=0;d+=66;b[i]=(i&1?cy:cx)+(i<2?-d:d);r->word[5+i]=(uint32_t)((int64_t)b[i]*384/65536);}
 for(int i=0;i<10;i++){lm[i]=(i&1?cy:cx)+(int32_t)((int64_t)sigmoid(real_q16(kps[best*10+i],kt->scale_q24))*65536/32767)-32768;
  r->word[9+i]=(uint32_t)((int64_t)lm[i]*384/65536);if(lm[i]<0||lm[i]>65536)flags|=32;}
 if(b[0]<0||b[1]<0||b[2]>65536||b[3]>65536||b[2]<=b[0]||b[3]<=b[1])flags|=16;
 if((int64_t)(b[2]-b[0])*384<(int64_t)h->min_face*65536||(int64_t)(b[3]-b[1])*384<(int64_t)h->min_face*65536)flags|=64;
 int64_t dx=(int64_t)(lm[0]-lm[2])*384/4096,dy=(int64_t)(lm[1]-lm[3])*384/4096;
 if(dx*dx+dy*dy<(int64_t)h->min_eye*h->min_eye*256)flags|=128;
 uint32_t valid=align_rgb(rgb,lm,scratch);flags|=quality(scratch,h,valid);r->word[25]=flags;
 r->word[30]=bf_crc32(scratch,112*112*3);
 if(flags){r->word[1]=BF_QUALITY;return 0;}
 tt=ts(id);input=arena+tt[id->input].offset;for(int i=0;i<112*112*3;i++)input[i]=qpixel(scratch[i]);
 if(bf_net(id,arena,input,progress)){r->word[1]=BF_SYSTEM_ERROR;r->word[2]=~0u;r->word[24]=11;return -1;}
 int16_t embedding[128];if(bf_embedding_q15(id,arena,embedding)){r->word[1]=BF_SYSTEM_ERROR;r->word[2]=~0u;r->word[24]=12;return -1;}
 r->word[31]=bf_crc32(embedding,128*2);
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
 return 0;
}
int bf_run(const void *bundle,const uint8_t *rgb,int8_t *arena,uint8_t *scratch,BFResult *r,BFProgress progress){
 return bf_run_verified(bundle,rgb,arena,scratch,r,progress,bf_crc32(rgb,384*384*3));
}
