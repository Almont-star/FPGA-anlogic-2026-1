#include "bface.h"
int l06_native_embedding(const void *bundle,const unsigned char *rgb,signed char *arena,unsigned char *scratch,BFResult *r,short *embedding){
 int e=bf_run(bundle,rgb,arena,scratch,r,0);if(e)return e;
 if(r->word[1]!=BF_REGISTERED&&r->word[1]!=BF_UNKNOWN)return 1;
 const BFHeader *h=bundle;return bf_embedding_q15((const void*)((const unsigned char*)bundle+h->id),arena,embedding);
}
