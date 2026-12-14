SEARCH_DIR(.)
__DYNAMIC = 0;

MEMORY
{
    /*
     * Part C Memory Map
     *
     * Instruction Memory : 0x00000000 - 0x00000FFF
     * Data Memory        : 0x00001000 - 0x00001FFF
     * GPIO               : 0x10000000 - 0x1000000F
     *
     * 0x00001000 is reserved for WRITE_ADR.
     */

    instrram  : ORIGIN = 0x00000000, LENGTH = 0x1000
    resultmem : ORIGIN = 0x00001000, LENGTH = 0x4
    dataram   : ORIGIN = 0x00001004, LENGTH = 0x5FC
    stack     : ORIGIN = 0x00001600, LENGTH = 0xA00
    gpio      : ORIGIN = 0x10000000, LENGTH = 0x10
}

_min_stack   = 0x500;
_stack_len   = LENGTH(stack);
_stack_start = ORIGIN(stack) + LENGTH(stack);

_result_addr = ORIGIN(resultmem);

SECTIONS
{
    .vectors :
    {
        . = ALIGN(4);
        KEEP(*(.vectors))
    } > instrram

    .text :
    {
        . = ALIGN(4);
        _stext = .;

        *(.text)
        *(.text.*)

        _etext = .;

        __CTOR_LIST__ = .;
        LONG((__CTOR_END__ - __CTOR_LIST__) / 4 - 2)
        *(.ctors)
        LONG(0)
        __CTOR_END__ = .;

        __DTOR_LIST__ = .;
        LONG((__DTOR_END__ - __DTOR_LIST__) / 4 - 2)
        *(.dtors)
        LONG(0)
        __DTOR_END__ = .;

        *(.lit)
        *(.shdata)

        _endtext = .;
    } > instrram

    /*
     * Fixed ISR address for CV32E40P.
     * C++ must set mtvec = 0x00000F00.
     */
    .isr_vector 0x00000F00 :
    {
        . = ALIGN(4);
        KEEP(*(.isr_vector))
        KEEP(*(.isr_vector.*))
    } > instrram

    .preinit_array :
    {
        PROVIDE_HIDDEN(__preinit_array_start = .);
        KEEP(*(.preinit_array))
        PROVIDE_HIDDEN(__preinit_array_end = .);
    } > dataram

    .init_array :
    {
        PROVIDE_HIDDEN(__init_array_start = .);
        KEEP(*(SORT(.init_array.*)))
        KEEP(*(.init_array))
        PROVIDE_HIDDEN(__init_array_end = .);
    } > dataram

    .fini_array :
    {
        PROVIDE_HIDDEN(__fini_array_start = .);
        KEEP(*(SORT(.fini_array.*)))
        KEEP(*(.fini_array))
        PROVIDE_HIDDEN(__fini_array_end = .);
    } > dataram

    .rodata :
    {
        . = ALIGN(4);
        *(.rodata)
        *(.rodata.*)
    } > dataram

    .shbss :
    {
        . = ALIGN(4);
        *(.shbss)
    } > dataram

    .data :
    {
        . = ALIGN(4);
        sdata = .;
        _sdata = .;

        *(.data)
        *(.data.*)
        *(.sdata)
        *(.sdata.*)

        edata = .;
        _edata = .;
    } > dataram

    .bss :
    {
        . = ALIGN(4);
        _bss_start = .;

        *(.bss)
        *(.bss.*)
        *(.sbss)
        *(.sbss.*)
        *(COMMON)

        _bss_end = .;
        _end = .;
    } > dataram

    .stack (NOLOAD) :
    {
        . = ALIGN(4);
        . = . + _min_stack;
        . = ALIGN(4);

        stack = .;
        _stack = .;
    } > stack
}
