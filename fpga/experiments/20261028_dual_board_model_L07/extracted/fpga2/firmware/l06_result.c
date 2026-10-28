#include "l06_result.h"
#include <string.h>
uint16_t l06_crc16(const uint8_t *p,uint32_t n){uint16_t c=0xffff;while(n--){c^=(uint16_t)*p++<<8;for(int j=0;j<8;j++)c=(uint16_t)((c&0x8000)?(c<<1)^0x1021:c<<1);}return c;}
static void p16(uint8_t *p,uint16_t x){p[0]=(uint8_t)x;p[1]=(uint8_t)(x>>8);}
static void p32(uint8_t *p,uint32_t x){for(uint32_t i=0;i<4;i++)p[i]=(uint8_t)(x>>(8*i));}
int l06_encode_result(const L06Result *r,uint8_t b[40]){
 if(r->state>6||r->detection>32767||r->margin>65534)return -1;
 if(r->flags==0x80){
  if((r->state!=4&&r->state!=6)||r->frame_id||r->pixel_crc||r->inference_ms||r->detection||r->score||r->margin)return -1;
 }else if(r->flags!=1)return -1;
 if(r->state==1){if(r->identity<1||r->identity>3||r->warning!=(r->identity!=1))return -1;}
 else if(r->identity||r->warning!=(r->state==2))return -1;
 if(r->state==1||r->state==2){
  if(r->x>=1280||r->y>=720||!r->width||!r->height||r->width>1280-r->x||r->height>720-r->y)return -1;
 }else if(r->x||r->y||r->width||r->height)return -1;
 memset(b,0,40);b[0]=0xd3;b[1]=0xa4;b[2]=4;b[3]=40;b[4]=r->state;b[5]=r->identity;b[6]=r->warning;b[7]=r->flags;
 p32(b+8,r->frame_id);p16(b+12,r->x);p16(b+14,r->y);p16(b+16,r->width);p16(b+18,r->height);p16(b+20,r->detection);p16(b+22,(uint16_t)r->score);p16(b+24,r->margin);p32(b+28,r->inference_ms);p32(b+32,r->pixel_crc);p16(b+36,1);
 uint16_t c=l06_crc16(b+2,36);b[38]=(uint8_t)(c>>8);b[39]=(uint8_t)c;return 0;
}
