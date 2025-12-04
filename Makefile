# Makefile for our simple kernel

# Tools
CC = gcc
AS = nasm
LD = ld

# C flags
# -m32: Compile for 32-bit architecture
# -ffreestanding: Don't assume a standard library is present
# -nostdlib: Don't link against the standard library
# -Wall -Wextra: Enable all warnings
CFLAGS = -m32 -ffreestanding -nostdlib -Wall -Wextra -g

# Assembler flags
# -f elf32: Output format is 32-bit ELF
ASFLAGS = -f elf32

# Linker flags
# -m elf_i386: Use the 32-bit i386 ELF format
LDFLAGS = -m elf_i386

# Source files
C_SOURCES = kernel.c
ASM_SOURCES = boot.s

# Object files
C_OBJECTS = $(C_SOURCES:.c=.o)
ASM_OBJECTS = $(ASM_SOURCES:.s=.o)

# Target executable
TARGET = kernel.bin

all: $(TARGET)

$(TARGET): $(ASM_OBJECTS) $(C_OBJECTS) linker.ld
	$(LD) $(LDFLAGS) -T linker.ld -o $(TARGET) $(ASM_OBJECTS) $(C_OBJECTS)

%.o: %.c
	$(CC) $(CFLAGS) -c $< -o $@

%.o: %.s
	$(AS) $(ASFLAGS) $< -o $@

iso: $(TARGET) grub.cfg
	mkdir -p iso/boot/grub
	cp $(TARGET) iso/boot/
	cp grub.cfg iso/boot/grub/
	grub-mkrescue -o myos.iso iso

clean:
	rm -f $(TARGET) $(C_OBJECTS) $(ASM_OBJECTS) myos.iso
	rm -rf iso
