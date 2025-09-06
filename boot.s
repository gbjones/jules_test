; boot.s - A simple bootloader for a Multiboot 2-compliant kernel.
; This file is written in NASM syntax.

; Constants from multiboot2.h
MB2_HEADER_MAGIC        equ 0xe85250d6
MB2_ARCH_I386           equ 0
MB2_HEADER_TAG_END      equ 0

; The section for the Multiboot 2 header. It must be placed at the beginning
; of the executable file and be 8-byte aligned.
section .multiboot
align 8
mb2_header:
    dd MB2_HEADER_MAGIC     ; Magic number
    dd MB2_ARCH_I386        ; Architecture (i386)
    dd mb2_header_end - mb2_header ; Header length
    ; Checksum
    dd -(MB2_HEADER_MAGIC + MB2_ARCH_I386 + (mb2_header_end - mb2_header))

    ; End tag. This tag indicates the end of the header.
    dw MB2_HEADER_TAG_END
    dw 0
    dd 8
mb2_header_end:

; The main code section.
section .text
global _start
extern cmain ; The C kernel's main function

_start:
    ; The bootloader loads us into 32-bit protected mode.
    ; The Multiboot 2 magic number is in EAX, and a pointer to the
    ; boot information structure is in EBX.

    ; We need to set up a stack before we can do much else.
    mov esp, stack_top

    ; It's good practice to reset the EFLAGS register.
    push 0
    popf

    ; Push the Multiboot 2 boot information pointer (from EBX) and the magic
    ; number (from EAX) onto the stack. These will be the arguments to our
    ; C kernel's main function.
    push ebx
    push eax

    ; Call our C kernel.
    call cmain

    ; If the kernel ever returns, which it shouldn't, we'll halt the system.
    cli ; Clear interrupts first.
.hang:
    hlt ; Halt the CPU.
    jmp .hang

; The BSS section is used for uninitialized data. We'll use it for our stack.
section .bss
align 16
stack_bottom:
    resb 16384 ; Reserve 16 KiB for the stack
stack_top:
