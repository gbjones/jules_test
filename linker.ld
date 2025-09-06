/*
 * linker.ld - A linker script for our simple kernel.
 */

ENTRY(_start) /* The entry point of our kernel. */

SECTIONS {
    /* The kernel will be loaded at 1 MiB. */
    . = 1M;

    /* The .multiboot section must come first. */
    .multiboot ALIGN(8) : {
        KEEP(*(.multiboot))
    }

    /* The .text section contains the executable code. */
    .text : {
        *(.text)
    }

    /* The .rodata section contains read-only data. */
    .rodata : {
        *(.rodata)
    }

    /* The .data section contains initialized data. */
    .data : {
        *(.data)
    }

    /* The .bss section contains uninitialized data. */
    .bss : {
        *(.bss)
    }
}
