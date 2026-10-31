/* Generated from config/flash_partition.json; edit that file and regenerate. */
#ifndef L06_FLASH_LAYOUT_H
#define L06_FLASH_LAYOUT_H
#define L06_FLASH_CAPACITY 0x01000000u
#define L06_FLASH_BASE 0x00800000u
#define L06_FLASH_SPAN 0x00800000u
#define L06_MODEL_OFFSET 0x00000100u
#define L06_FLASH_ERASE_BYTES 0x00010000u
#define L06_FLASH_PAGE_BYTES 0x00000100u
#define L06_FLASH_HEADER_BYTES 0x00000040u
#define L06_FLASH_MAGIC 0x464d364cu
#define L06_FLASH_FORMAT 0x00000001u
#define L06_MODEL_ABI 0x00000005u
#define L06_MODEL_GENERATION 0x00000001u
#define L06_JEDEC_SUPPORTED(id) ((id)==0x20ba18u || (id)==0x20bb18u || (id)==0xc84018u || (id)==0xc86018u)
#endif
