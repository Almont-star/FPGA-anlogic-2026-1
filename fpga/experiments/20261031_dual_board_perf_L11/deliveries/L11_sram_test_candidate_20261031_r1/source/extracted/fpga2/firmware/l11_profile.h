#ifndef L11_PROFILE_H
#define L11_PROFILE_H
#include <stdint.h>
#define L11_METRIC_WORDS 20
#define L11_PROFILE_WORDS 41
enum { L11_COPY, L11_SYNC_PRE, L11_CONFIG, L11_WAIT, L11_SYNC_POST,
       L11_HW_CYCLES, L11_MACS, L11_READ_LINES, L11_WRITE_LINES, L11_OPS };
extern uint32_t *l11_pending, *l11_last;
extern uint32_t *l11_metrics;
#endif
