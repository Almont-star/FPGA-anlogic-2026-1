#ifndef BFACE_H
#define BFACE_H
#include <stdint.h>
#include <stddef.h>
/* All files are little endian; offsets in a net are relative to that net. */
#define BF_MAGIC 0x31424642u
#define NET_MAGIC 0x3154454eu
#define BF_VERSION 5u
#define BF_FRAME 384
#define BF_FIXED_PROFILE 0x32434146u /* FAC2: detector + fixed-center unaligned identity */
#define BF_FIXED_FLAG 3u
#define BF_FRAME_BYTES (BF_FRAME*BF_FRAME*3u)
#define BF_MAX_BUNDLE (8u*1024u*1024u)
#define BF_MAX_ARENA (32u*1024u*1024u)
#define BF_FACE 112
#define BF_MAX_TENSORS 256
#define BF_MAX_OPS 256
#define BF_MAX_GALLERY 32
enum {OP_CONV=1,OP_ADD=2,OP_CLIP=3};
enum {BF_REGISTERED=1,BF_UNKNOWN=2,BF_QUALITY=3,BF_SYSTEM_ERROR=4,BF_NO_FACE=5};
typedef struct {uint32_t magic,version,bytes,crc,det,id,gallery,ngallery;
 uint32_t warning_mask; int32_t tau_q15,delta_q15,face_tau_q15;
 uint32_t min_face,min_eye,min_lap,max_dark_q15,max_bright_q15,flags;
 uint32_t reserved[14];} BFHeader; /* 128 bytes; CRC skips only bytes[12:16] */
typedef struct {uint32_t magic,nops,ntensors,input,outputs[3],nout;
 uint32_t arena_bytes,tensors,ops,bytes,reserved[4];} Net; /* 64 */
typedef struct {uint32_t offset,h,w,c; int32_t scale_q24; uint32_t reserved[3];} Tensor;
typedef struct {uint32_t kind,a,b,out,kh,kw,sh,sw,pt,pl,groups,weights,bias,mult,shift;
 int32_t lo,hi,ma,sa,mb,sb; uint32_t reserved[11];} Op;
typedef struct {uint32_t identity; int16_t vector[128];} Gallery; /* 260 */
typedef struct {uint32_t word[32];} BFResult;
typedef void (*BFProgress)(uint32_t op);
uint32_t bf_crc32(const void *p,uint32_t n);
uint32_t bf_crc_update(uint32_t c,uint8_t b);
uint32_t bf_bundle_crc32(const void *p,uint32_t n);
uint64_t bf_isqrt(uint64_t x);
int bf_validate(const void *bundle,uint32_t bytes);
int bf_net(const Net *net,int8_t *arena,const int8_t *input,BFProgress progress);
int bf_run(const void *bundle,const uint8_t *rgb,int8_t *arena,uint8_t *scratch,BFResult *result,BFProgress progress);
/* Only firmware owning a committed, unchanged frame may supply its CRC. */
int bf_run_verified(const void *bundle,const uint8_t *rgb,int8_t *arena,uint8_t *scratch,BFResult *result,BFProgress progress,uint32_t image_crc);
/* Wire identity uses the original 160x90 snapshot, not its detector letterbox. */
int bf_run_wire_verified(const void *bundle,const uint8_t *wire160x90,const uint8_t *rgb384,int8_t *arena,uint8_t *scratch,BFResult *result,BFProgress progress,uint32_t image_crc);
void l07_fixed_roi(const uint8_t *rgb160x90,uint8_t *rgb112);
/* Diagnostic 384-square input: center [48,48,336,336), no letterbox inverse. */
void l07_fixed_roi384(const uint8_t *rgb384,uint8_t *rgb112);
void l06_letterbox(const uint8_t *rgb160x90,uint8_t *rgb384);
int l06_bbox(const int32_t box384[4],uint16_t box720[4]);
int bf_embedding_q15(const Net *net,const int8_t *arena,int16_t out[128]);
#endif
