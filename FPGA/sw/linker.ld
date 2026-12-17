/* The instruction ROM is 1024 words (4 KiB) mapped at 0x0000_0000.
   The CPU resets to PC = 0, so .text must start there. */
OUTPUT_ARCH( "riscv" )
ENTRY( _start )

MEMORY
{
    ROM (rx)  : ORIGIN = 0x00000000, LENGTH = 4K
    RAM (rwx) : ORIGIN = 0x10000000, LENGTH = 1K
}

SECTIONS
{
    .text : {
        *(.text.init)
        *(.text)
        *(.text.*)
    } > ROM

    .rodata : {
        *(.rodata)
        *(.rodata.*)
    } > ROM

    .data : {
        *(.data)
        *(.data.*)
    } > RAM

    .bss : {
        *(.bss)
        *(.bss.*)
    } > RAM

    _end = .;
}
