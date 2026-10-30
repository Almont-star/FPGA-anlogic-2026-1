#ifndef L06_FLASH_H
#define L06_FLASH_H
#include <stdint.h>
#include "l06_flash_layout.h"
int l06_flash_boot(uint8_t *dst,uint32_t capacity,uint32_t *size);
int l06_flash_command(uint8_t cmd,const uint8_t *packet,uint32_t n,uint8_t *response,uint32_t *response_size);
#endif

