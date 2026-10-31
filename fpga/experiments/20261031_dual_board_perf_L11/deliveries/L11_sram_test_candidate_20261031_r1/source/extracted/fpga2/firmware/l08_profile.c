#include "l08_profile.h"
#include "l11_profile.h"
#include <string.h>
uint32_t l08_pending[L08_PROFILE_WORDS],l08_last[L08_PROFILE_WORDS];
#if defined(__riscv)
uint32_t *l11_pending,*l11_last,*l11_metrics;
#else
static uint32_t native_metrics[2*L11_METRIC_WORDS];
uint32_t *l11_pending=native_metrics,*l11_last=native_metrics+L11_METRIC_WORDS;
uint32_t *l11_metrics=native_metrics;
#endif
void l08_profile_begin(uint32_t frame){
 memset(l08_pending,0,sizeof(l08_pending));
 l08_pending[0]=0x3146504c;l08_pending[1]=1;l08_pending[2]=sizeof(l08_pending);
 l08_pending[3]=L08_FUSED_PREPROCESS?4:0;l08_pending[4]=frame;l08_pending[6]=50000000;
 l08_pending[7]=l08_last[7]+1;
 memset(l11_pending,0,L11_METRIC_WORDS*4u);
}
void l08_profile_finish(uint32_t state,uint64_t total,uint32_t transport){
 l08_pending[3]|=1u|((state>=4)?2u:0u);l08_pending[5]=state;
 l08_pending[15]=(uint32_t)total;l08_pending[16]=(uint32_t)(total>>32);
 l08_pending[17]=transport;
 memcpy(l08_last,l08_pending,sizeof(l08_last));
 memcpy(l11_last,l11_pending,L11_METRIC_WORDS*4u);
}
