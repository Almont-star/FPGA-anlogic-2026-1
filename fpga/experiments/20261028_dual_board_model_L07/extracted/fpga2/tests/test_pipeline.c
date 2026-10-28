/* Direct white-box tests of integer geometry/quality, not model accuracy. */
#include "../firmware/pipeline.c"
#include <assert.h>
#include <stdlib.h>
#include <stdio.h>
int main(void){
 uint8_t *rgb=malloc(384*384*3),*out=malloc(112*112*3);assert(rgb&&out);
 for(int y=0;y<384;y++)for(int x=0;x<384;x++){
  rgb[(y*384+x)*3]=(uint8_t)x;rgb[(y*384+x)*3+1]=(uint8_t)y;rgb[(y*384+x)*3+2]=(uint8_t)((x+y)/2);
 }
 const int32_t canonical[10]={9803,13234,18824,13184,14342,18365,10637,23646,18107,23604};
 int32_t lm[10];for(int i=0;i<10;i++)lm[i]=(int32_t)(((int64_t)canonical[i]*65536+49152)/(256*384));
 uint32_t valid=align_rgb(rgb,lm,out);printf("identity warp valid=%u/%u\n",valid,112u*112u);
 /* Q4 landmark rounding may put the outermost row/col just outside zero,
    where zero-padding applies. Check interior geometry, not false 100% cover. */
 assert(valid>=110*110);
 for(int y=1;y<111;y++)for(int x=1;x<111;x++){
  assert(abs(out[(y*112+x)*3]-x)<=1);assert(abs(out[(y*112+x)*3+1]-y)<=1);
 }
 BFHeader h={.min_lap=40,.max_dark_q15=18022,.max_bright_q15=18022};
 memset(out,0,112*112*3);assert((quality(out,&h,0)&11)==11);
 memset(out,255,112*112*3);assert((quality(out,&h,112*112)&12)==12);
 memset(lm,0,sizeof(lm));assert(align_rgb(rgb,lm,out)==0);
 assert(qpixel(0)==-127&&qpixel(255)==127&&qpixel(127)==0&&qpixel(128)==0);
 free(rgb);free(out);puts("native pipeline PASS identity warp <=1px, degenerate landmarks, dark/bright/flat/coverage quality, input quantization");return 0;
}
