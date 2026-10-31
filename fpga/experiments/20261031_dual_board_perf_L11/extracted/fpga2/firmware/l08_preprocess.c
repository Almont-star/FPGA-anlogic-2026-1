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
/* Cache unrounded horizontal products. Their maximum is 255*256=65280;
 * the only pixel rounding remains after the full two-dimensional blend. */
static void horizontal_row(const uint8_t *src,uint16_t *out){
 int32_t position=-75;uint32_t remainder=1;
 for(uint32_t x=0;x<384;x++){
  int32_t q=position;if(q<0)q=0;if(q>159*256)q=159*256;
  uint32_t x0=(uint32_t)q>>8,x1=x0<159?x0+1:x0,fx=(uint32_t)q&255;
  for(uint32_t c=0;c<3;c++)out[x*3+c]=(uint16_t)(src[x0*3+c]*(256-fx)+src[x1*3+c]*fx);
  /* floor((2*x+1)*160/3)-128, including the original unclamped phase. */
  position+=106;remainder+=2;if(remainder>=3){position++;remainder-=3;}
 }
}
void l08_detector_input(const uint8_t *src,int8_t *out){
 uint16_t rows[2][384*3],pair_sum[192*3];
 uint32_t tags[2]={0xffffffffu,0xffffffffu};
 int32_t position=-75;uint32_t remainder=1;
 /* Effective rows [42,150) are all overwritten below. */
 memset(out,(uint8_t)quantize(0),42u*192u*3u);
 memset(out+150u*192u*3u,(uint8_t)quantize(0),42u*192u*3u);
 for(uint32_t pair=0;pair<108;pair++){
  for(uint32_t row=0;row<2;row++){
   int32_t q=position;
   if(q<0)q=0;if(q>89*256)q=89*256;
   uint32_t y0=(uint32_t)q>>8,y1=y0<89?y0+1:y0,fy=(uint32_t)q&255;
   if(tags[y0&1]!=y0){horizontal_row(src+y0*160*3,rows[y0&1]);tags[y0&1]=y0;}
   if(tags[y1&1]!=y1){horizontal_row(src+y1*160*3,rows[y1&1]);tags[y1&1]=y1;}
   const uint16_t *a=rows[y0&1],*b=rows[y1&1];
   for(uint32_t x=0;x<192;x++)for(uint32_t c=0;c<3;c++){
    uint32_t p=x*6+c,i=x*3+c;
    uint32_t v0=(a[p]*(256-fy)+b[p]*fy+32768)>>16;
    uint32_t v1=(a[p+3]*(256-fy)+b[p+3]*fy+32768)>>16;
    if(!row)pair_sum[i]=(uint16_t)(v0+v1);
    else out[(pair+42)*192*3+i]=quantize((pair_sum[i]+v0+v1+2)/4);
   }
   position+=106;remainder+=2;if(remainder>=3){position++;remainder-=3;}
  }
 }
}
