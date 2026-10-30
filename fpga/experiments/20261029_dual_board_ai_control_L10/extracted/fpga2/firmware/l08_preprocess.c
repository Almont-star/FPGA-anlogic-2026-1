#include "l08_profile.h"
#include <string.h>
/* Exact for the uint8 pixels and rounded 2x2 means accepted here. */
static int8_t quantize(int32_t v){return (int8_t)(v-127-(v>>7));}
void l08_detector_reference(const uint8_t *rgb,int8_t *out){
 for(int y=0;y<192;y++)for(int x=0;x<192;x++)for(int c=0;c<3;c++){
  int p=((2*y)*384+2*x)*3+c;
  out[(y*192+x)*3+c]=quantize((rgb[p]+rgb[p+3]+rgb[p+1152]+rgb[p+1155]+2)/4);
 }
}
/* Same Q8 interpolation and uint8 rounding as l06_letterbox, then the
 * original rounded 2x2 average, then quantization. Only two RGB rows live
 * on the BRAM stack; no 384x384 intermediate is written to DDR. */
void l08_detector_input(const uint8_t *src,int8_t *out){
 uint16_t xi[384],xf[384];uint8_t rows[2][384*3];
 for(uint32_t x=0;x<384;x++){
  int32_t q=(int32_t)(((2*x+1)*160*128)/384)-128;
  if(q<0)q=0;if(q>159*256)q=159*256;xi[x]=(uint16_t)(q>>8);xf[x]=(uint16_t)(q&255);
 }
 /* Effective rows [42,150) are all overwritten below. */
 memset(out,(uint8_t)quantize(0),42u*192u*3u);
 memset(out+150u*192u*3u,(uint8_t)quantize(0),42u*192u*3u);
 for(uint32_t pair=0;pair<108;pair++){
  for(uint32_t row=0;row<2;row++){
   uint32_t y=pair*2+row;
   int32_t q=(int32_t)(((2*y+1)*90*128)/216)-128;
   if(q<0)q=0;if(q>89*256)q=89*256;
   uint32_t y0=(uint32_t)q>>8,y1=y0<89?y0+1:y0,fy=(uint32_t)q&255;
   for(uint32_t x=0;x<384;x++){
    uint32_t x0=xi[x],x1=x0<159?x0+1:x0,fx=xf[x];
    for(uint32_t c=0;c<3;c++){
     uint32_t a=src[(y0*160+x0)*3+c]*(256-fx)+src[(y0*160+x1)*3+c]*fx;
     uint32_t b=src[(y1*160+x0)*3+c]*(256-fx)+src[(y1*160+x1)*3+c]*fx;
     rows[row][x*3+c]=(uint8_t)((a*(256-fy)+b*fy+32768)>>16);
    }
   }
  }
  for(uint32_t x=0;x<192;x++)for(uint32_t c=0;c<3;c++){
   uint32_t p=x*6+c;
   out[((pair+42)*192+x)*3+c]=quantize((rows[0][p]+rows[0][p+3]+rows[1][p]+rows[1][p+3]+2)/4);
  }
 }
}
