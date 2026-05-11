CC = gcc
AS = as 
LD = ld

CFLAGS = -m32 -ffreestanding -nostdlib -nostdinc -fno-builtin
LDFLAGS = -m elf_i386 -T linker.ld

all : shinos.iso

boot.o: src/boot.s
	$(AS) --32 src/boot.s -o boot.o

kernel.o: src/kernel.c
	$(CC) $(CFLAGS) -c src/kernel.c -o kernel.o

kernel.elf: boot.o kernel.o
	$(LD) $(LDFLAGS) boot.o kernel.o -o kernel.elf

shinos.iso: kernel.elf
	mkdir -p iso/boot/grub
	cp kernel.elf iso/boot/kernel.elf
	cp grub/grub.cfg iso/boot/grub/grub.cfg
	grub-mkrescue -o shinos.iso iso

run: shinos.iso
	qemu-system-i386 -cdrom shinos.iso

clean:
	rm -f *.o kernel.elf shinos.iso
	rm -rf iso
