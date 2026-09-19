#ifndef ASSET_LOADER_H
#define ASSET_LOADER_H
#include <stdint.h>
#define ASSET_MAGIC 0x54535341u /* ASCII ASST in little-endian memory */
typedef struct { uint32_t magic, address, bytes, crc32; } asset_header_t;
// board_uart_read_byte and board_uart_write_byte are supplied by the official BSP port layer.
int asset_receive_uart(void);
#endif
