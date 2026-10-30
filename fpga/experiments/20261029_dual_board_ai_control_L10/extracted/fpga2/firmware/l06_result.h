#ifndef L06_RESULT_H
#define L06_RESULT_H
#include <stdint.h>
typedef struct {
 uint8_t state,identity,warning,flags;
 uint32_t frame_id;
 uint16_t x,y,width,height,detection;
 int16_t score;
 uint16_t margin;
 uint32_t inference_ms,pixel_crc;
} L06Result;
int l06_encode_result(const L06Result *r,uint8_t out[40]);
uint16_t l06_crc16(const uint8_t *p,uint32_t n);
#endif
