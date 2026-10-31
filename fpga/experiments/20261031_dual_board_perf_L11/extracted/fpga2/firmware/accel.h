#ifndef BF_ACCEL_H
#define BF_ACCEL_H
#include "bface.h"
#if !defined(__riscv) && !defined(L06_NATIVE_ORACLE)
#error "B-board inference firmware must target RISC-V; no native CNN backend is supplied."
#endif
int bf_accel_net(const Net *net,int8_t *arena,const int8_t *input,BFProgress progress);
int bf_accel_capable(const Net *net);
void bf_accel_set_deadline(uint32_t start);
void bf_accel_clear_deadline(void);
int bf_accel_sync(void);
#endif
