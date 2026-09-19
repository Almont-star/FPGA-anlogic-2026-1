#include "bitblt_full_driver.h"

// The official BSP supplies bsp_printf and timer functions.  Keep those calls
// behind this small porting layer so this source also compiles standalone.
extern void bsp_printf(const char *fmt, ...);
static uint32_t seed=0x13579bdfu;
static uint32_t prng(void) { seed=seed*1664525u+1013904223u; return seed; }
static uint16_t sprite_color(unsigned n) { return (uint16_t)(0x001f | ((n&31u)<<11)); }

static void cpu_fill(uint16_t *base, unsigned x, unsigned y, unsigned w, unsigned h, uint16_t color) {
    unsigned r,c; for(r=0;r<h;r++) for(c=0;c<w;c++) base[(y+r)*640u+x+c]=color;
}

// Call this after board UART, DDR and timer initialization.  The caller can
// run mode=0 for CPU baseline or mode=1 for BitBlt hardware acceleration.
void bitblt_demo_run_frame(unsigned sprite_count, unsigned mode) {
    unsigned i; uint32_t back=BITBLT_BACK_BASE;
    if(mode==0) {
        cpu_fill((uint16_t *)(uintptr_t)back,0,0,640,480,0x0000);
        for(i=0;i<sprite_count;i++) { unsigned x=prng()%608u,y=prng()%448u; cpu_fill((uint16_t *)(uintptr_t)back,x,y,32,32,sprite_color(i)); }
    } else {
        bitblt_fill(back,BITBLT_STRIDE,640,480,0x0000);
        for(i=0;i<sprite_count;i++) { unsigned x=prng()%608u,y=prng()%448u; bitblt_fill(back+(y*640u+x)*2u,BITBLT_STRIDE,32,32,sprite_color(i)); }
    }
    bitblt_request_display(back);
    bsp_printf("mode=%u sprites=%u last_cycles=%u\r\n",mode,sprite_count,bitblt_cycles());
}
