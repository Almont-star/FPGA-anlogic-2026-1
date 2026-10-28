/* Maintainer-only native C oracle. Never linked into board host client. */
#include "bface.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static unsigned char *readfile(const char *p,size_t *n){FILE *f=fopen(p,"rb");if(!f)exit(2);fseek(f,0,SEEK_END);long z=ftell(f);rewind(f);if(z<0)exit(3);*n=(size_t)z;unsigned char *b=malloc(*n?*n:1);if(!b||fread(b,1,*n,f)!=*n)exit(4);fclose(f);return b;}
int main(int argc,char **argv){
 if(argc!=5)return 1;size_t nn,xn,bn;unsigned char *nb=readfile(argv[1],&nn),*x=readfile(argv[2],&xn),*b=readfile(argv[3],&bn);
 if(nn<sizeof(Net))return 5;Net *n=(void*)nb;Tensor *t=(void*)(nb+n->tensors);unsigned char *a=calloc(n->arena_bytes,1);if(!a||xn+bn>n->arena_bytes)return 6;
 memcpy(a+xn,b,bn);if(bf_net(n,(void*)a,(void*)x,0))return 7;Tensor *o=t+n->outputs[0];size_t count=o->h*o->w*o->c;
 FILE *f=fopen(argv[4],"wb");if(!f||fwrite(a+o->offset,1,count,f)!=count)return 8;fclose(f);free(a);free(nb);free(x);free(b);return 0;
}
