#include "l06_flash.h"
#include "bface.h"
#include "string.h"
/* Ordinary user QSPI, single-bit mode 0. No configuration pin primitive. */
#ifdef L06_FLASH_TEST
extern int l06_test_byte(uint8_t tx,uint8_t *rx);
extern void l06_test_cs(uint32_t high);
extern uint32_t l06_test_cycles(void);
#define SPI_CS(x) l06_test_cs(x)
#define NOW() l06_test_cycles()
static int byte(uint8_t tx,uint8_t *rx){return l06_test_byte(tx,rx);}
#else
#define SPI_REG(o) (*(volatile uint32_t *)(uintptr_t)(0x20000300u+(o)))
static uint32_t now(void){uint32_t c;__asm__ volatile("rdcycle %0":"=r"(c));return c;}
#define NOW() now()
#define SPI_CS(x) (SPI_REG(0)=(x))
static int byte(uint8_t tx,uint8_t *rx){
 uint32_t t=NOW();while(SPI_REG(8)&1u)if((uint32_t)(NOW()-t)>1000000u)return -1;
 SPI_REG(4)=tx;t=NOW();while(SPI_REG(8)&1u)if((uint32_t)(NOW()-t)>1000000u)return -1;
 *rx=(uint8_t)SPI_REG(4);return 0;
}
#endif
static uint32_t get32(const uint8_t *p){return (uint32_t)p[0]|((uint32_t)p[1]<<8)|((uint32_t)p[2]<<16)|((uint32_t)p[3]<<24);}
static void set32(uint8_t *p,uint32_t x){for(uint32_t i=0;i<4;i++)p[i]=(uint8_t)(x>>(8*i));}
static int send(uint8_t x){uint8_t ignored;return byte(x,&ignored);}
static int begin(uint8_t op){SPI_CS(0);return send(op);}
static int address(uint32_t a){return send((uint8_t)(a>>16))||send((uint8_t)(a>>8))||send((uint8_t)a)?-1:0;}
static void end(void){SPI_CS(1);}
static int read_flash(uint32_t a,uint8_t *p,uint32_t n){
 if(a>L06_FLASH_CAPACITY||n>L06_FLASH_CAPACITY-a)return -1;
 int e=begin(3)||address(a);for(uint32_t i=0;!e&&i<n;i++)e=byte(0xff,p+i);
 end();return e?-1:0;
}
static int jedec(uint32_t *id){
 uint8_t b[3];int e=begin(0x9f);for(int i=0;!e&&i<3;i++)e=byte(0xff,b+i);end();
 if(e)return -1;*id=((uint32_t)b[0]<<16)|((uint32_t)b[1]<<8)|b[2];
 /* Reviewed 128-Mbit N25Q/GD parts only. An unknown device is read-only. */
 return L06_JEDEC_SUPPORTED(*id)?0:-2;
}
static int status(uint8_t *s){int e=begin(5)||byte(0xff,s);end();return e?-1:0;}
static int wait_ready(uint32_t budget){uint32_t t=NOW();uint8_t s;do{if(status(&s))return -1;if(!(s&1))return 0;}while((uint32_t)(NOW()-t)<=budget);return -1;}
static int write_enable(void){uint8_t s;if(wait_ready(250000000u)||begin(6)){end();return -1;}end();return status(&s)||(s&3)!=2?-1:0;}
static int erase64(uint32_t a){if(write_enable())return -1;int e=begin(0xd8)||address(a);end();return e||wait_ready(250000000u)?-1:0;}
static int program(uint32_t a,const uint8_t *p,uint32_t n){
 if(!n||n>256u||(a&255u)+n>256u||write_enable())return -1;
 int e=begin(2)||address(a);for(uint32_t i=0;!e&&i<n;i++)e=send(p[i]);end();return e||wait_ready(5000000u)?-1:0;
}
static int header(uint8_t h[64],int allow_previous){
 if(read_flash(L06_FLASH_BASE,h,64))return -1;
 uint32_t n=get32(h+8);
 if(get32(h)!=L06_FLASH_MAGIC||get32(h+4)!=L06_FLASH_FORMAT||n<128u||n>L06_FLASH_SPAN-L06_MODEL_OFFSET||(get32(h+16)!=L06_MODEL_ABI&&!(allow_previous&&get32(h+16)==4u))||get32(h+20)!=L06_MODEL_GENERATION||get32(h+56)||bf_crc32(h,60)!=get32(h+60))return -2;
 return 0;
}
int l06_flash_boot(uint8_t *dst,uint32_t capacity,uint32_t *size){
 uint32_t id;uint8_t h[64];*size=0;SPI_CS(1);
 if(jedec(&id))return -1;if(header(h,0))return -2;
 uint32_t n=get32(h+8);if(n>capacity)return -3;
 if(read_flash(L06_FLASH_BASE+L06_MODEL_OFFSET,dst,n))return -4;
 if(bf_crc32(dst,n)!=get32(h+12))return -5;*size=n;return 0;
}
static uint32_t armed_bytes,armed_crc,erased_to,written;
static void disarm(void){armed_bytes=0;armed_crc=0;erased_to=0;written=0;}
/* A blank header is insufficient evidence that the entire target range is free. */
static int partition_safe(uint32_t target){
 uint8_t h[64],chunk[64];uint32_t old_end=0;
 if(!header(h,1))old_end=(get32(h+8)+L06_MODEL_OFFSET+65535u)&~65535u;
 for(uint32_t off=0;off<target;off+=sizeof(chunk)){
  if(old_end&&off<old_end)continue;
  if(read_flash(L06_FLASH_BASE+off,chunk,sizeof(chunk)))return -1;
  for(uint32_t i=0;i<sizeof(chunk);i++)if(chunk[i]!=255)return -2;
 }
 return 0;
}
int l06_flash_command(uint8_t cmd,const uint8_t *p,uint32_t n,uint8_t *out,uint32_t *out_n){
 uint32_t id=0;int known=jedec(&id);*out_n=0;
 if(cmd==0x20){
  if(n)return -10;uint8_t h[64];set32(out,id);set32(out+4,known?0:L06_FLASH_CAPACITY);set32(out+8,L06_FLASH_BASE);set32(out+12,L06_FLASH_SPAN);set32(out+16,L06_MODEL_OFFSET);set32(out+20,!header(h,0));*out_n=24;return 0;
 }
 if(cmd==0x21){
  if(n!=8)return -11;uint32_t a=get32(p),count=get32(p+4);
  if(count>1000u||a>L06_FLASH_CAPACITY||count>L06_FLASH_CAPACITY-a)return -12;
  if(read_flash(a,out,count))return -13;*out_n=count;return 0;
 }
 if(known){disarm();return -14;}
 if(cmd==0x22){
  disarm();if(n!=16||get32(p+8)!=id||get32(p+12)!=0x36564f4cu)return -15;
  uint32_t size=get32(p);if(size<128u||size>L06_FLASH_SPAN-L06_MODEL_OFFSET)return -16;
  uint32_t target=(size+L06_MODEL_OFFSET+65535u)&~65535u;
  if(partition_safe(target))return -17;armed_bytes=size;armed_crc=get32(p+4);return 0;
 }
 if(!armed_bytes)return -18;
 uint32_t target=(armed_bytes+L06_MODEL_OFFSET+65535u)&~65535u;
 if(cmd==0x23){
  if(n!=4||get32(p)!=erased_to||erased_to>=target||written){disarm();return -19;}
  if(erase64(L06_FLASH_BASE+erased_to)){disarm();return -20;}erased_to+=65536u;return 0;
 }
 if(cmd==0x24){
  if(n<5||n>260u||erased_to!=target||get32(p)!=written||n-4>armed_bytes-written){disarm();return -21;}
  uint32_t count=n-4,a=L06_FLASH_BASE+L06_MODEL_OFFSET+written;
  if(program(a,p+4,count)){disarm();return -22;}
  uint8_t check[256];if(read_flash(a,check,count)){disarm();return -23;}
  for(uint32_t i=0;i<count;i++)if(check[i]!=p[4+i]){disarm();return -24;}
  written+=count;return 0;
 }
 if(cmd==0x25){
  if(n!=32||written!=armed_bytes){disarm();return -25;}
  uint32_t c=~0u;uint8_t check[256];
  for(uint32_t a=0;a<written;a+=sizeof(check)){
   uint32_t count=written-a;if(count>sizeof(check))count=sizeof(check);
   if(read_flash(L06_FLASH_BASE+L06_MODEL_OFFSET+a,check,count)){disarm();return -26;}
   for(uint32_t i=0;i<count;i++)c=bf_crc_update(c,check[i]);
  }
  if(~c!=armed_crc){disarm();return -27;}
  uint8_t h[64];memset(h,0,sizeof(h));set32(h,L06_FLASH_MAGIC);set32(h+4,L06_FLASH_FORMAT);set32(h+8,written);set32(h+12,armed_crc);set32(h+16,L06_MODEL_ABI);set32(h+20,L06_MODEL_GENERATION);memcpy(h+24,p,32);set32(h+60,bf_crc32(h,60));
  if(program(L06_FLASH_BASE,h,sizeof(h))){disarm();return -28;}
  uint8_t verify[64];if(read_flash(L06_FLASH_BASE,verify,64)){disarm();return -29;}
  for(uint32_t i=0;i<64;i++)if(h[i]!=verify[i]){disarm();return -30;}
  disarm();return 0;
 }
 disarm();return -31;
}

