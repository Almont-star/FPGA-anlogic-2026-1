#ifndef BF_ACCEL_H
#define BF_ACCEL_H
#include "bface.h"
#if !defined(__riscv)
#error "B-board inference firmware must target RISC-V; no native CNN backend is supplied."
#endif
int bf_accel_net(const Net *net,int8_t *arena,const int8_t *input,BFProgress progress);
int bf_accel_capable(const Net *net);
int bf_accel_sync(void);
#endif
