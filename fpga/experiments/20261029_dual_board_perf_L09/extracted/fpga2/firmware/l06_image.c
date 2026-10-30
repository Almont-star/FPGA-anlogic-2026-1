#include "bface.h"
#include <string.h>
/* Pixel centers, Q8 fractions, round nearest after 2D bilinear. The 160x90
 * image occupies x=0..383,y=84..299; all remaining rows are black. */
void l06_letterbox(const uint8_t *src,uint8_t *dst){
 uint16_t xi[384],xf[384];
 for(uint32_t x=0;x<384;x++){
  int32_t q=(int32_t)(((2*x+1)*160*128)/384)-128;
  if(q<0)q=0;if(q>159*256)q=159*256;xi[x]=(uint16_t)(q>>8);xf[x]=(uint16_t)(q&255);
 }
 memset(dst,0,384u*384u*3u);
 for(uint32_t y=0;y<216;y++){
  int32_t q=(int32_t)(((2*y+1)*90*128)/216)-128;
  if(q<0)q=0;if(q>89*256)q=89*256;
  uint32_t y0=(uint32_t)q>>8,y1=y0<89?y0+1:y0,fy=(uint32_t)q&255;
  for(uint32_t x=0;x<384;x++){
   uint32_t x0=xi[x],x1=x0<159?x0+1:x0,fx=xf[x];
   for(uint32_t c=0;c<3;c++){
    uint32_t a=src[(y0*160+x0)*3+c]*(256-fx)+src[(y0*160+x1)*3+c]*fx;
    uint32_t b=src[(y1*160+x0)*3+c]*(256-fx)+src[(y1*160+x1)*3+c]*fx;
    dst[((y+84)*384+x)*3+c]=(uint8_t)((a*(256-fy)+b*fy+32768)>>16);
   }
  }
 }
}

static int clamp(int32_t x,int limit){return x<0?0:(x>limit?limit:x);}
int l06_bbox(const int32_t a[4],uint16_t b[4]){
 /* Reject malformed detector coordinates before multiplication. The detector
  * emits at most a few image widths; cap corrupt results without overflow. */
 for(uint32_t i=0;i<4;i++)if(a[i]<-4096||a[i]>4096)return -1;
 int x0=clamp(a[0]*10/3,1280),y0=clamp((a[1]-84)*10/3,720);
 int x1=clamp((a[2]*10+2)/3,1280),y1=clamp(((a[3]-84)*10+2)/3,720);
 if(x1<=x0||y1<=y0)return -1;
 b[0]=(uint16_t)x0;b[1]=(uint16_t)y0;b[2]=(uint16_t)(x1-x0);b[3]=(uint16_t)(y1-y0);return 0;
}

/* Crop boundaries are half-open; output is uint8 RGB HWC without mirroring.
 * Q22 coefficients and a rounded uint8 intermediate match Pillow BILINEAR
 * for the 68 -> 112 enlargement. The 384 diagnostic reduction deliberately
 * uses the same two-tap rule, not Pillow's wider downsampling filter. */
static void fixed_roi(const uint8_t *src,uint8_t *dst,uint32_t width,uint32_t side,uint32_t left,uint32_t top){
 uint16_t xi[112];uint32_t xf[112];
 for(uint32_t x=0;x<112;x++){
  int32_t q=(int32_t)((2*x+1)*side)-112;
  if(q<0)q=0;if(q>(int32_t)(side-1)*224)q=(int32_t)(side-1)*224;
  xi[x]=(uint16_t)(q/224);xf[x]=(((uint32_t)q%224)*(1u<<22)+112)/224;
 }
 for(uint32_t y=0;y<112;y++){
  uint32_t y0=xi[y],y1=y0+1<side?y0+1:y0,fy=xf[y];
  for(uint32_t x=0;x<112;x++){
   uint32_t x0=xi[x],x1=x0+1<side?x0+1:x0,fx=xf[x];
   for(uint32_t c=0;c<3;c++){
    uint32_t a=(src[((top+y0)*width+left+x0)*3+c]*((1u<<22)-fx)+src[((top+y0)*width+left+x1)*3+c]*fx+(1u<<21))>>22;
    uint32_t b=(src[((top+y1)*width+left+x0)*3+c]*((1u<<22)-fx)+src[((top+y1)*width+left+x1)*3+c]*fx+(1u<<21))>>22;
    dst[(y*112+x)*3+c]=(uint8_t)((a*((1u<<22)-fy)+b*fy+(1u<<21))>>22);
   }
  }
 }
}
void l07_fixed_roi(const uint8_t *src,uint8_t *dst){fixed_roi(src,dst,160,68,46,11);}
void l07_fixed_roi384(const uint8_t *src,uint8_t *dst){fixed_roi(src,dst,384,288,48,48);}
