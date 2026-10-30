#ifndef L08_PROFILE_H
#define L08_PROFILE_H
#include <stdint.h>
#ifndef L08_FUSED_PREPROCESS
#define L08_FUSED_PREPROCESS 0
#endif
/* LPF1, version, bytes, flags, frame, state, Hz, generation; seven stages,
 * 64-bit total (lo/hi), return transport cycles, reserved x2. All LE uint32. */
#define L08_PROFILE_WORDS 20
extern uint32_t l08_pending[L08_PROFILE_WORDS],l08_last[L08_PROFILE_WORDS];
static inline uint32_t l08_tick(void){
#ifdef __riscv
 uint32_t x;__asm__ volatile("rdcycle %0":"=r"(x));return x;
#else
 return 0;
#endif
}
void l08_profile_begin(uint32_t frame);
void l08_profile_finish(uint32_t state,uint64_t total,uint32_t transport);
void l08_detector_input(const uint8_t *wire,int8_t *out);
void l08_detector_reference(const uint8_t *rgb,int8_t *out);
#endif
