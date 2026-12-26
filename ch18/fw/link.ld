/* link.ld - Project 18: everything in the 16 KB RAM at address 0. */
MEMORY { RAM (rwx) : ORIGIN = 0x00000000, LENGTH = 16K }
ENTRY(_start)
SECTIONS {
  .text : { *(.text.start) *(.text .text.*) } > RAM
  .rodata : { *(.rodata .rodata.* .srodata .srodata.*) } > RAM
  .data : {
    *(.data .data.*)
    __global_pointer$ = . + 0x800;     /* gp reaches 2 KB either side */
    *(.sdata .sdata.*)
  } > RAM
  .bss (NOLOAD) : {
    __bss_start = .;
    *(.bss .bss.* .sbss .sbss.* COMMON)
    __bss_end = .;
  } > RAM
  __stack_top = ORIGIN(RAM) + LENGTH(RAM);
}
