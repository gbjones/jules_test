#include "multiboot2.h"

// The VGA text mode buffer is located at physical memory address 0xB8000.
// It is a grid of 80x25 characters. Each character is a 16-bit value:
// 8 bits for the character code and 8 bits for the color attribute.
volatile unsigned short *vga_buffer = (unsigned short *)0xB8000;
const int VGA_COLS = 80;
const int VGA_ROWS = 25;

// A simple function to print a string to the screen.
void print_string(const char *str, int row, int col, unsigned char color) {
    int offset = row * VGA_COLS + col;
    while (*str) {
        // The high byte is the color attribute, the low byte is the character.
        vga_buffer[offset] = (unsigned short)*str | ((unsigned short)color << 8);
        str++;
        offset++;
    }
}

// The main entry point for our C kernel.
// It is called from the assembly code in boot.s.
void cmain(unsigned long magic, unsigned long addr) {
    // We don't use the boot information address in this simple example,
    // but it's passed by the bootloader.
    (void) addr;

    // Clear the screen to a blank state.
    for (int row = 0; row < VGA_ROWS; row++) {
        for (int col = 0; col < VGA_COLS; col++) {
            vga_buffer[row * VGA_COLS + col] = ' ' | (0x07 << 8); // White on black
        }
    }

    // Check if the magic number passed by the bootloader is correct.
    if (magic == MULTIBOOT2_BOOTLOADER_MAGIC) {
        // Green text on a black background
        print_string("Kernel loaded successfully by a Multiboot 2-compliant bootloader!", 0, 0, 0x0A);
    } else {
        // Red text on a black background
        print_string("Error: Not loaded by a Multiboot 2-compliant bootloader.", 0, 0, 0x0C);
    }
}
