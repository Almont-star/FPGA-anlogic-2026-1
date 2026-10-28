#include "bface.h"
#include "kernel_selftest.h"
#include <stdio.h>
#include <assert.h>
int main(void){
 assert(sizeof(BFHeader)==128&&sizeof(Net)==64&&sizeof(Tensor)==32&&sizeof(Op)==128&&sizeof(Gallery)==260);
 assert(bf_crc32("123456789",9)==0xcbf43926u);
 uint8_t header[128]={0};uint32_t before=bf_bundle_crc32(header,128);
 header[12]=99;assert(bf_bundle_crc32(header,128)==before);
 header[32]=2;assert(bf_bundle_crc32(header,128)!=before);
 assert(bf_kernel_selftest()==0);
 for(int i=-10000;i<10000;i++)assert(bf_requant(i,1,1)==(i<0?-((-i+1)/2):(i+1)/2));
 for(uint64_t i=0;i<100000;i+=17){uint64_t q=bf_isqrt(i);assert(q*q<=i&&(q+1)*(q+1)>i);}
 assert(bf_isqrt(UINT64_MAX)==UINT32_MAX);
 uint8_t bad[128]={0};assert(bf_validate(bad,128)!=0);
 puts("native kernels PASS ABI CRC normal/depthwise Conv residual ReLU6 requant sqrt malformed model");return 0;
}
