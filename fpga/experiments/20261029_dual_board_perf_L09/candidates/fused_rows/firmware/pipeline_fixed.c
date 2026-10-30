/* r15 fixed-region identity ONLY. No detector, landmarks or alignment.
 * RGB112 is supplied by a deterministic center-square crop/resize, not a PC NN.
 * A fixed crop is NOT evidence that a face exists. UNKNOWN includes backgrounds.
 */
#include "bface.h"
#include <string.h>
/* EXACT for all uint8 RGB values: round((254*x-32385)/255), ties away.
 * Both 127 and 128 map to zero. No CPU multiply/divide or approximation. */
static int8_t qpixel(uint8_t x){return (int8_t)((int32_t)x-(x<128?127:128));}
int bf_run_verified(const void *bundle,const uint8_t *rgb,int8_t *arena,uint8_t *scratch,BFResult *r,BFProgress progress,uint32_t image_crc){
 (void)scratch;const BFHeader *h=bundle;memset(r,0,sizeof(*r));
 r->word[0]=BF_MAGIC;r->word[1]=BF_SYSTEM_ERROR;r->word[2]=~0u;
 r->word[23]=image_crc;r->word[26]=h->crc;r->word[30]=image_crc;
 /* FIXED INPUT bounds, never a detected face box. */
 r->word[7]=112;r->word[8]=112;
 const Net *id=(const void*)((const uint8_t*)bundle+h->id);
 const Tensor *tt=(const void*)((const uint8_t*)id+id->tensors);
 int8_t *input=arena+tt[id->input].offset;uint32_t dark=0,bright=0;
 for(uint32_t i=0;i<112u*112u;i++){
  const uint8_t *p=rgb+3*i;uint32_t gray=(77u*p[0]+150u*p[1]+29u*p[2]+128u)>>8;
  dark+=gray<=5;bright+=gray>=250;
  for(uint32_t c=0;c<3;c++)input[3*i+c]=qpixel(p[c]);
 }
 /* Cheap exposure gate only; NOT face-presence or noise classification. */
 if((uint64_t)dark*32767>(uint64_t)h->max_dark_q15*112*112)r->word[25]|=2;
 if((uint64_t)bright*32767>(uint64_t)h->max_bright_q15*112*112)r->word[25]|=4;
 if(r->word[25]){r->word[1]=BF_QUALITY;r->word[2]=0;return 0;}
 if(bf_net(id,arena,input,progress)){r->word[24]=11;return -1;}
 int16_t embedding[128];if(bf_embedding_q15(id,arena,embedding)){r->word[24]=12;return -1;}
 r->word[31]=bf_crc32(embedding,sizeof(embedding));
 int32_t scores[32];for(int i=0;i<32;i++)scores[i]=-32768;
 const Gallery *g=(const void*)((const uint8_t*)bundle+h->gallery);
 for(uint32_t i=0;i<h->ngallery;i++){
  int64_t dot=0;for(int j=0;j<128;j++)dot+=(int32_t)embedding[j]*g[i].vector[j];
  int32_t s=(int32_t)(dot/32767);if(s>scores[g[i].identity])scores[g[i].identity]=s;
 }
 int who=0;int32_t top=-32768,second=-32768;
 for(int i=1;i<32;i++){if(scores[i]>top){second=top;top=scores[i];who=i;}else if(scores[i]>second)second=scores[i];}
 r->word[19]=(uint32_t)top;r->word[20]=(uint32_t)(top-second);r->word[1]=BF_UNKNOWN;r->word[2]=0;
 if(top>=h->tau_q15&&top-second>=h->delta_q15){r->word[1]=BF_REGISTERED;r->word[3]=(uint32_t)who;r->word[2]=(h->warning_mask>>who)&1u;}
 return 0;
}
int bf_run(const void *bundle,const uint8_t *rgb,int8_t *arena,uint8_t *scratch,BFResult *r,BFProgress progress){
 return bf_run_verified(bundle,rgb,arena,scratch,r,progress,bf_crc32(rgb,112u*112u*3u));
}
