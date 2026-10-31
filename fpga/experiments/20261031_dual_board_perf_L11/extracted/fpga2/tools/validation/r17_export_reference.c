/* OFFLINE diagnostic oracle only. Never linked into the board-connected host. */
#include "../../firmware/bface.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static const Net *net; static int8_t *arena; static const char *prefix;
static void capture(uint32_t op){
 const Tensor *tt=(const void*)((const uint8_t*)net+net->tensors);
 const Op *oo=(const void*)((const uint8_t*)net+net->ops);
 const Tensor *t=tt+oo[op-1].out;char path[1024];
 snprintf(path,sizeof(path),"%s_%03u.bin",prefix,op);FILE *f=fopen(path,"wb");if(!f)exit(10);
 fwrite(arena+t->offset,1,t->h*t->w*t->c,f);fclose(f);
}
int main(int argc,char **argv){
 if(argc!=4)return 2;FILE *f=fopen(argv[1],"rb");if(!f)return 3;
 fseek(f,0,SEEK_END);long n=ftell(f);rewind(f);uint8_t *bundle=malloc(n);fread(bundle,1,n,f);fclose(f);
 uint8_t rgb[112*112*3];f=fopen(argv[2],"rb");if(!f||fread(rgb,1,sizeof(rgb),f)!=sizeof(rgb))return 4;fclose(f);
 net=(const void*)(bundle+((const BFHeader*)bundle)->id);arena=calloc(1,net->arena_bytes);prefix=argv[3];
 const Tensor *tt=(const void*)((const uint8_t*)net+net->tensors);int8_t *input=arena+tt[net->input].offset;
 for(unsigned i=0;i<sizeof(rgb);i++)input[i]=(int8_t)((int)rgb[i]-(rgb[i]<128?127:128));
 if(bf_net(net,arena,input,capture))return 5;
 int16_t e[128];if(bf_embedding_q15(net,arena,e))return 6;
 char path[1024];snprintf(path,sizeof(path),"%s_embedding.q15",prefix);f=fopen(path,"wb");if(!f)return 7;
 fwrite(e,1,sizeof(e),f);fclose(f);printf("OFFLINE_REFERENCE_EXPORTED ops=%u embedding_crc=%u\n",net->nops,bf_crc32(e,sizeof(e)));
 free(arena);free(bundle);return 0;
}
