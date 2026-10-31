ENTRY(_start)
MEMORY { bram (rwx) : ORIGIN = 0, LENGTH = 24K }
__stack_top = ORIGIN(bram) + LENGTH(bram);
SECTIONS {
 .text : { *(.text.start) *(.text*) *(.rodata*) } > bram
 .data : { *(.data*) *(.sdata*) } > bram
 .bss (NOLOAD) : { . = ALIGN(4); __bss_start = .; *(.bss*) *(.sbss*) *(COMMON) . = ALIGN(4); __bss_end = .; } > bram
 ASSERT(__bss_end < 0x4000, "Firmware overlaps reserved 8KiB stack")
}
