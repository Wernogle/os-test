CC = i686-elf-gcc
AS = nasm
ZIG = zig
CFLAGS = -std=gnu99 -ffreestanding -O2 -Wall -Wextra
LDFLAGS = -T linker.ld -ffreestanding -O2 -nostdlib

all: myos.iso

boot.o: boot.asm
	$(AS) -f elf32 boot.asm -o boot.o

kernel.o: kernel.c
	$(CC) -c kernel.c -o kernel.o $(CFLAGS)

# ... (старое)

zig_terminal.o: zig_terminal.zig
	$(ZIG) build-obj zig_terminal.zig -target x86-freestanding -O ReleaseSmall -femit-bin=zig_terminal.o

zig_allocator.o: zig_allocator.zig
	$(ZIG) build-obj zig_allocator.zig -target x86-freestanding -O ReleaseSmall -femit-bin=zig_allocator.o

myos.bin: boot.o kernel.o zig_terminal.o zig_allocator.o linker.ld
	$(CC) -o myos.bin $(LDFLAGS) boot.o kernel.o zig_terminal.o zig_allocator.o -lgcc

myos.iso: myos.bin grub.cfg
	mkdir -p isodir/boot/grub
	cp myos.bin isodir/boot/
	cp grub.cfg isodir/boot/grub/
	i686-elf-grub-mkrescue -o myos.iso isodir

clean:
	rm -rf *.o myos.bin myos.iso isodir kernel.h  # Добавил kernel.h, если удалишь

run: myos.iso
	qemu-system-i386 -cdrom myos.iso

.PHONY: all clean run
