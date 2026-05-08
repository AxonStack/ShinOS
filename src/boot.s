/* boot entry code: GRUB reaches this file first */

.set ALIGN,    1<<0             # means loaded modules should be aligned
.set MEMINFO,  1<<1             # means memory info should be provided
.set FLAGS,    ALIGN | MEMINFO  # these are teh feature bits describing what the kernel wants
.set MAGIC,    0x1BADB002       # this is the number that grub looks for
                                # the value used here coems from the multiboot setup
.set CHECKSUM, -(MAGIC + FLAGS) # this is chosen in a way that magic + flag + checksum ==0 

.section .multiboot             # puts the header in its own section
.align 4                        # aligns the header properly in memory/file layout
.long MAGIC
.long FLAGS
.long CHECKSUM

.section .text                  # puts the code in the executable code section
.global start                   # exposes start so the linker can use it as the kernel entry symbol
.extern kernel_main             # tells the assembler that kernel_main exsits in another file , which will be kernel.c

start:                          # this label tells from where the kernel execution will begin from once the linker scipt names it as the entry
    call kernel_main            # transfers control to C code from the assembly hell yeahhh

hang:                           # if we ever are returned then c[u shoudl not move into random memory 
    cli
    hlt
    jmp hang
