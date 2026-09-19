#include "asset_loader.h"
extern int board_uart_read_byte(void);     // returns 0..255, or negative on timeout
extern void board_uart_write_byte(uint8_t value);
static uint32_t crc32_step(uint32_t c,uint8_t b) { unsigned i;c^=b;for(i=0;i<8;i++)c=(c>>1)^((c&1u)?0xedb88320u:0u);return c; }
int asset_receive_uart(void) {
    asset_header_t h; uint8_t *p=(uint8_t *)&h; volatile uint8_t *dst; uint32_t crc=0xffffffffu,i; int ch;
    for(i=0;i<sizeof(h);i++) { ch=board_uart_read_byte(); if(ch<0)return -1; p[i]=(uint8_t)ch; }
    if(h.magic!=ASSET_MAGIC || h.bytes==0 || h.address<0x00100000u)return -2;
    dst=(volatile uint8_t *)(uintptr_t)h.address;
    for(i=0;i<h.bytes;i++) { ch=board_uart_read_byte();if(ch<0)return -3;dst[i]=(uint8_t)ch;crc=crc32_step(crc,(uint8_t)ch); }
    crc=~crc; if(crc!=h.crc32)return -4; board_uart_write_byte('A');board_uart_write_byte('C');board_uart_write_byte('K');return 0;
}
