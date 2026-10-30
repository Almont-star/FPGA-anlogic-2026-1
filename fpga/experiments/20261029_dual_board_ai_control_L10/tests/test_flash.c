#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "l06_flash.h"
static uint8_t busy_stuck,wel_block,corrupt_program;
static uint32_t clock_step=100;
static int same(const uint8_t *a,const uint8_t *b,uint32_t n){for(uint32_t i=0;i<n;i++)if(a[i]!=b[i])return 0;return 1;}
static uint8_t mem[0x1000000],cs=1,op,wel,rx_fail;static uint32_t pos,addr,clock_n,id=0x20ba18u,erases,programs;
uint32_t bf_crc_update(uint32_t c,uint8_t b){c^=b;for(int i=0;i<8;i++)c=(c&1)?(c>>1)^0xedb88320u:c>>1;return c;}
uint32_t bf_crc32(const void *v,uint32_t n){const uint8_t *p=v;uint32_t c=~0u;while(n--)c=bf_crc_update(c,*p++);return ~c;}
uint32_t l06_test_cycles(void){clock_n+=clock_step;return clock_n;}
void l06_test_cs(uint32_t v){
 if(v&&!cs){if(op==6&&!wel_block)wel=1;if(op==2&&pos>4){wel=0;programs++;}if(op==0xd8&&pos==4&&wel){if(addr<0x800000u)abort();memset(mem+(addr&~65535u),255,65536);wel=0;erases++;}}
 if(!v&&cs){pos=0;addr=0;op=0;}cs=(uint8_t)v;
}
int l06_test_byte(uint8_t tx,uint8_t *rx){
 if(rx_fail||cs)return -1;*rx=255;
 if(!pos)op=tx;
 else if(op==0x9f)*rx=(uint8_t)(id>>(8*(3-pos)));
 else if(op==5)*rx=(uint8_t)((wel?2:0)|(busy_stuck?1:0));
 else if(op==3||op==2||op==0xd8){
  if(pos<=3)addr=(addr<<8)|tx;
  else if(op==3)*rx=mem[addr++];
  else if(op==2&&wel){if(addr<0x800000u)abort();mem[addr++]&=(uint8_t)(tx^((corrupt_program&&pos==4)?1:0));}
 }
 pos++;return 0;
}
static void p32(uint8_t *p,uint32_t v){for(int i=0;i<4;i++)p[i]=(uint8_t)(v>>(i*8));}
#define CHECK(x) do{if(!(x)){fprintf(stderr,"FAIL line %d: %s\n",__LINE__,#x);return 1;}}while(0)
int main(void){
 memset(mem,255,sizeof(mem));mem[0]=0x12;mem[0x7fffff]=0x34;uint8_t out[1024],p[264],payload[700],dst[700];uint32_t n,size;
 for(uint32_t i=0;i<sizeof(payload);i++)payload[i]=(uint8_t)(i*17+3);
 CHECK(l06_flash_boot(dst,sizeof(dst),&size)<0&&size==0);
 CHECK(!l06_flash_command(0x20,0,0,out,&n)&&n==24);
 p32(p,0x7fffff);p32(p+4,2);CHECK(!l06_flash_command(0x21,p,8,out,&n)&&out[0]==0x34&&out[1]==255);
 p32(p,0xffffffffu);p32(p+4,2);CHECK(l06_flash_command(0x21,p,8,out,&n)<0);
 p32(p,700);p32(p+4,bf_crc32(payload,700));p32(p+8,id);p32(p+12,0x36564f4cu);
 mem[0x800300]=0x44;CHECK(l06_flash_command(0x22,p,16,out,&n)<0&&erases==0);mem[0x800300]=255;
 id=0x123456;CHECK(l06_flash_command(0x22,p,16,out,&n)<0);id=0x20ba18;
 CHECK(!l06_flash_command(0x22,p,16,out,&n));p32(p,0);CHECK(!l06_flash_command(0x23,p,4,out,&n)&&erases==1);
 CHECK(l06_flash_boot(dst,sizeof(dst),&size)<0);
 for(uint32_t off=0;off<700;){uint32_t count=700-off;if(count>256)count=256;p32(p,off);memcpy(p+4,payload+off,count);CHECK(!l06_flash_command(0x24,p,count+4,out,&n));off+=count;}
 CHECK(l06_flash_boot(dst,sizeof(dst),&size)<0);memset(p,0x77,32);CHECK(!l06_flash_command(0x25,p,32,out,&n));
 CHECK(!l06_flash_boot(dst,sizeof(dst),&size)&&size==700&&same(dst,payload,700));
 CHECK(mem[0]==0x12&&mem[0x7fffff]==0x34&&programs==4);
 mem[0x800100]^=1;CHECK(l06_flash_boot(dst,sizeof(dst),&size)<0&&size==0);mem[0x800100]^=1;
 CHECK(l06_flash_boot(dst,100,&size)<0);rx_fail=1;CHECK(l06_flash_boot(dst,700,&size)<0);rx_fail=0;
 p32(p,700);p32(p+4,bf_crc32(payload,700));p32(p+8,id);p32(p+12,0x36564f4cu);CHECK(!l06_flash_command(0x22,p,16,out,&n));
 p32(p,65536);CHECK(l06_flash_command(0x23,p,4,out,&n)<0);p32(p,0);CHECK(l06_flash_command(0x23,p,4,out,&n)<0);
 /* A device that never clears WIP must fail without issuing an erase. */
 p32(p,700);p32(p+4,bf_crc32(payload,700));p32(p+8,id);p32(p+12,0x36564f4cu);
 CHECK(!l06_flash_command(0x22,p,16,out,&n));
 uint32_t erase_before=erases;busy_stuck=1;clock_step=10000000u;p32(p,0);
 CHECK(l06_flash_command(0x23,p,4,out,&n)<0&&erases==erase_before);
 busy_stuck=0;clock_step=100;CHECK(l06_flash_command(0x23,p,4,out,&n)<0);
 /* Failed WREN must also disarm, rather than reporting a successful erase. */
 p32(p,700);p32(p+4,bf_crc32(payload,700));p32(p+8,id);p32(p+12,0x36564f4cu);
 CHECK(!l06_flash_command(0x22,p,16,out,&n));wel_block=1;p32(p,0);
 CHECK(l06_flash_command(0x23,p,4,out,&n)<0&&erases==erase_before);wel_block=0;
 /* Readback detects a silently damaged program and leaves no bootable header. */
 p32(p,700);p32(p+4,bf_crc32(payload,700));p32(p+8,id);p32(p+12,0x36564f4cu);
 CHECK(!l06_flash_command(0x22,p,16,out,&n));p32(p,0);CHECK(!l06_flash_command(0x23,p,4,out,&n));
 p32(p,0);memcpy(p+4,payload,256);corrupt_program=1;
 CHECK(l06_flash_command(0x24,p,260,out,&n)<0);corrupt_program=0;
 CHECK(l06_flash_command(0x24,p,260,out,&n)<0);
 CHECK(l06_flash_boot(dst,700,&size)<0&&size==0);
 CHECK(mem[0]==0x12&&mem[0x7fffff]==0x34);
 puts("PASS flash: JEDEC/partition boundaries, backup read, high-only erase/program, header-last commit, readback, corrupt/truncated/unknown, WIP/WEL timeout and readback-fault guards");return 0;
}
