/* Explicit OFFLINE integer oracle/enrollment only; never called by board host. */
#include "../firmware/bface.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static void *load(const char *p,uint32_t *n){FILE *f=fopen(p,"rb");if(!f)return NULL;fseek(f,0,SEEK_END);long z=ftell(f);rewind(f);if(z<0||z>BF_MAX_BUNDLE){fclose(f);return NULL;}void *v=malloc((size_t)z);if(!v||fread(v,1,(size_t)z,f)!=(size_t)z){fclose(f);free(v);return NULL;}fclose(f);*n=(uint32_t)z;return v;}
static int save(const char *p,const void *b,size_t n){FILE *f=fopen(p,"wb");if(!f)return -1;int e=fwrite(b,1,n,f)!=n;fclose(f);return e;}
int main(int argc,char **argv){
 if(argc<3||argc>5){fprintf(stderr,"usage: fixed_native model.bfb --validate | rgb112.bin result.words [embedding.q15]\n");return 2;}
 uint32_t n;void *b=load(argv[1],&n);if(!b)return 3;int valid=bf_validate(b,n);if(valid){fprintf(stderr,"validate=%d\n",valid);free(b);return 4;}
 if(!strcmp(argv[2],"--validate")){free(b);return 0;}
 if(argc<4){free(b);return 2;}uint32_t m;uint8_t *rgb=load(argv[2],&m);if(!rgb||m!=BF_FRAME_BYTES){free(b);free(rgb);return 5;}
 int8_t *arena=calloc(1,BF_MAX_ARENA);uint8_t *scratch=calloc(1,BF_FRAME_BYTES);BFResult r;
 if(!arena||!scratch)return 6;int e=bf_run(b,rgb,arena,scratch,&r,NULL);
 if(save(argv[3],&r,sizeof(r)))e=-1;
 if(argc==5){const BFHeader *h=b;const Net *net=(const void*)((const uint8_t*)b+h->id);int16_t v[128];
  if(!r.word[31]||bf_embedding_q15(net,arena,v)||save(argv[4],v,sizeof(v)))e=-1;}
 free(arena);free(scratch);free(rgb);free(b);return e?7:0;
}
