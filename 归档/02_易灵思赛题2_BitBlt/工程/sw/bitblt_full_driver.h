#ifndef BITBLT_FULL_DRIVER_H
#define BITBLT_FULL_DRIVER_H
#include <stdint.h>

#ifndef BITBLT_BASE_ADDR
#define BITBLT_BASE_ADDR 0xF8100000u
#endif
#define BITBLT_FRONT_BASE 0x00100000u
#define BITBLT_BACK_BASE  0x00196000u
#define BITBLT_ASSET_BASE 0x00300000u
#define BITBLT_STRIDE     (640u * 2u)
#define BITBLT_TIMEOUT    20000000u

enum bitblt_op { BITBLT_FILL=0, BITBLT_COPY=1, BITBLT_ALPHA=2, BITBLT_COLOR_KEY=3 };
enum bitblt_result { BITBLT_OK=0, BITBLT_TIMEOUT_ERROR=-1, BITBLT_HW_ERROR=-2, BITBLT_ARGUMENT_ERROR=-3 };

typedef struct { uint32_t src, dst, src_stride, dst_stride; uint16_t width, height, color, key; uint8_t alpha; } bitblt_command_t;
int bitblt_submit(const bitblt_command_t *cmd, enum bitblt_op op);
int bitblt_fill(uint32_t dst, uint32_t stride, uint16_t width, uint16_t height, uint16_t color);
int bitblt_copy(uint32_t src, uint32_t dst, uint32_t src_stride, uint32_t dst_stride, uint16_t width, uint16_t height);
int bitblt_alpha(uint32_t src, uint32_t dst, uint32_t src_stride, uint32_t dst_stride, uint16_t width, uint16_t height, uint8_t alpha);
int bitblt_color_key(uint32_t src, uint32_t dst, uint32_t src_stride, uint32_t dst_stride, uint16_t width, uint16_t height, uint16_t key);
int bitblt_wait_done(uint32_t timeout);
void bitblt_request_display(uint32_t base);
uint32_t bitblt_cycles(void);
#endif
