#include "bitblt_full_driver.h"
#define REG32(off) (*(volatile uint32_t *)(BITBLT_BASE_ADDR + (off)))
#define CTRL 0x00u
#define STATUS 0x04u
#define SRC 0x08u
#define DST 0x0cu
#define SRC_STRIDE 0x10u
#define DST_STRIDE 0x14u
#define SIZE 0x18u
#define COLOR 0x1cu
#define CYCLES 0x20u
#define DISPLAY_NEXT 0x24u
#define ALPHA 0x28u
#define COLOR_KEY 0x2cu

int bitblt_wait_done(uint32_t timeout) {
    while (timeout--) {
        uint32_t s = REG32(STATUS);
        if (s & 4u) { REG32(STATUS)=4u; return BITBLT_HW_ERROR; }
        if (s & 2u) { REG32(STATUS)=2u; return BITBLT_OK; }
    }
    return BITBLT_TIMEOUT_ERROR;
}
int bitblt_submit(const bitblt_command_t *c, enum bitblt_op op) {
    if (!c || !c->width || !c->height || op > BITBLT_COLOR_KEY) return BITBLT_ARGUMENT_ERROR;
    if (REG32(STATUS) & 1u) return BITBLT_TIMEOUT_ERROR;
    REG32(SRC)=c->src; REG32(DST)=c->dst; REG32(SRC_STRIDE)=c->src_stride; REG32(DST_STRIDE)=c->dst_stride;
    REG32(SIZE)=((uint32_t)c->height<<16)|c->width; REG32(COLOR)=c->color; REG32(ALPHA)=c->alpha; REG32(COLOR_KEY)=c->key;
    REG32(STATUS)=6u; REG32(CTRL)=((uint32_t)op<<1)|1u;
    return bitblt_wait_done(BITBLT_TIMEOUT);
}
int bitblt_fill(uint32_t d,uint32_t ds,uint16_t w,uint16_t h,uint16_t color) { bitblt_command_t c={0,d,0,ds,w,h,color,0,255}; return bitblt_submit(&c,BITBLT_FILL); }
int bitblt_copy(uint32_t s,uint32_t d,uint32_t ss,uint32_t ds,uint16_t w,uint16_t h) { bitblt_command_t c={s,d,ss,ds,w,h,0,0,255}; return bitblt_submit(&c,BITBLT_COPY); }
int bitblt_alpha(uint32_t s,uint32_t d,uint32_t ss,uint32_t ds,uint16_t w,uint16_t h,uint8_t a) { bitblt_command_t c={s,d,ss,ds,w,h,0,0,a}; return bitblt_submit(&c,BITBLT_ALPHA); }
int bitblt_color_key(uint32_t s,uint32_t d,uint32_t ss,uint32_t ds,uint16_t w,uint16_t h,uint16_t k) { bitblt_command_t c={s,d,ss,ds,w,h,0,k,255}; return bitblt_submit(&c,BITBLT_COLOR_KEY); }
void bitblt_request_display(uint32_t base) { REG32(DISPLAY_NEXT)=base; }
uint32_t bitblt_cycles(void) { return REG32(CYCLES); }
