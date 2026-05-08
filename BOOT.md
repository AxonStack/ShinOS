# ShinOS Boot Process

This document explains the minimal boot flow for ShinOS and the files, tools, and build steps required to get from power-on to running your own kernel code in `QEMU`.

The target here is intentionally small:

- `x86` 32-bit
- `GRUB` as the bootloader
- a tiny kernel written in `C` with only the minimum assembly needed
- booting inside `QEMU`

## 1. The Big Picture

The boot flow is:

`BIOS/UEFI -> GRUB -> ShinOS kernel`

Each stage has a different job.

### BIOS or UEFI

This is firmware built into the machine or emulator.

Its job is to:

- start the CPU in a known state
- do early hardware setup
- find a bootable device such as a disk or ISO
- load the next stage

It does **not** understand your kernel directly.

### GRUB

`GRUB` is the bootloader.

Its job is to:

- live on the bootable medium
- provide a menu or boot entry
- understand the boot format your kernel uses
- load the kernel file into memory
- pass control to the kernel entry point

This saves you from writing your own disk reader and early boot code.

### Kernel

The kernel is the first real ShinOS code.

Its first job is only to prove:

- GRUB found the kernel
- the kernel was loaded correctly
- your code is now executing

At the start, the kernel can be extremely small.

## 2. Minimal Boot Strategy for ShinOS

For a beginner-friendly setup, the simplest path is:

1. Write a tiny kernel entry point.
2. Make the kernel compatible with `GRUB`.
3. Package it into a bootable ISO.
4. Start that ISO in `QEMU`.
5. Confirm your code runs.

This avoids needing to write:

- your own boot sector
- your own filesystem reader
- your own loader

## 3. Files You Usually Need

A minimal project layout can look like this:

```text
ShinOS/
├── BOOT.md
├── src/
│   ├── boot.s
│   └── kernel.c
├── linker.ld
├── grub/
│   └── grub.cfg
├── iso/
│   └── boot/
│       ├── grub/
│       └── kernel.elf
└── Makefile
```

What each part is responsible for:

- `src/boot.s`
  Holds the tiny assembly needed for boot compatibility and the kernel entry symbol.

- `src/kernel.c`
  Contains your first C function that runs after GRUB jumps into your kernel.

- `linker.ld`
  Tells the linker how to lay out the kernel in memory and what symbol is the entry point.

- `grub/grub.cfg`
  Tells GRUB which kernel file to load and which menu entry to show.

- `iso/`
  Temporary directory used to build the bootable ISO structure GRUB expects.

- `Makefile`
  Automates build, ISO creation, and emulator launch.

## 4. Tools Required

You need a small toolchain:

- `gcc`
  Compiles C code.

- `binutils`
  Provides tools like `ld` and `as`.

- `grub-mkrescue`
  Builds a bootable ISO containing GRUB.

- `xorriso`
  Usually needed by `grub-mkrescue` to create the ISO image.

- `qemu-system-i386`
  Runs the OS image in an emulator.

On many Linux systems, the packages are roughly:

- `gcc`
- `binutils`
- `grub-pc-bin`
- `grub-common`
- `xorriso`
- `qemu-system-x86`

Package names vary a little by distro.

## 5. How GRUB Loads the Kernel

The important idea is that GRUB does not load random bytes blindly.

Instead:

1. GRUB reads its config file.
2. The config contains a boot menu entry.
3. That entry points to your kernel file, usually an `ELF` binary.
4. GRUB loads the kernel into memory.
5. GRUB transfers execution to the kernel entry point.

So the handoff depends on three things being correct:

- the kernel binary format
- the GRUB config path
- the kernel entry symbol and link layout

If one of those is wrong, boot usually fails before your code runs.

## 6. Kernel Format Expectations

The common beginner approach is to produce a `32-bit ELF kernel`.

Why `ELF`:

- it has sections and metadata
- linkers understand it well
- GRUB knows how to load it cleanly

Why `32-bit x86`:

- simpler learning target
- less setup than a 64-bit long mode kernel
- widely used in OS tutorials

## 7. Minimal Build Flow

The build pipeline is:

1. Assemble the boot file.
2. Compile the C kernel file.
3. Link them into `kernel.elf`.
4. Create the GRUB ISO directory structure.
5. Copy `kernel.elf` and `grub.cfg` into that structure.
6. Use `grub-mkrescue` to build `shinos.iso`.
7. Boot the ISO with `QEMU`.

In compact form:

`boot.s + kernel.c -> object files -> kernel.elf -> bootable ISO -> QEMU`

## 8. ISO Layout GRUB Expects

Inside the bootable ISO, GRUB commonly expects something like this:

```text
iso/
└── boot/
    ├── kernel.elf
    └── grub/
        └── grub.cfg
```

This matters because GRUB loads files by path.

If your config says:

```text
multiboot /boot/kernel.elf
```

then that file must really exist at that path inside the ISO.

## 9. What a Minimal GRUB Config Does

A minimal `grub.cfg` usually:

- defines a menu entry
- tells GRUB which kernel file to load
- starts that kernel

Conceptually it says:

1. show menu entry `ShinOS`
2. load `/boot/kernel.elf`
3. boot it

That is the entire loader side of the project at the beginning.

## 10. What the Kernel Entry Point Does

Your first kernel entry point should do the smallest possible thing.

Common options are:

- write text directly to VGA text memory
- halt in an infinite loop

Why this is enough:

- if text appears, your code ran
- if the machine hangs in a controlled way, you know control reached your kernel

That is a successful first boot.

## 11. The Role of Assembly

You want minimal assembly, which is the right choice here.

Assembly is usually only needed for:

- defining the low-level entry symbol
- matching what the bootloader expects
- doing any setup before calling C

After that, control can move into a normal C function.

So the practical model is:

`GRUB -> tiny assembly stub -> C kernel main function`

## 12. Why a Linker Script Is Needed

Normal user programs rely on an operating system loader.

Your kernel does not have one.

The linker script exists to define:

- the entry point
- where sections like `.text`, `.data`, and `.bss` go
- the final layout of the kernel image

Without this, the kernel may build but not boot correctly.

## 13. End-to-End Boot Sequence

Here is the full ShinOS boot sequence in order:

1. `QEMU` starts the virtual machine.
2. The virtual firmware (`BIOS`) starts running.
3. BIOS searches for a bootable device.
4. The attached ISO is found.
5. BIOS starts `GRUB` from the ISO.
6. `GRUB` reads `grub.cfg`.
7. `GRUB` loads `kernel.elf` into memory.
8. `GRUB` jumps to the kernel entry point.
9. Your assembly entry code runs.
10. The assembly code calls your C kernel function.
11. ShinOS prints or loops, proving your code is alive.

## 14. Typical Failure Points

These are the most common reasons the first boot fails:

- wrong package names or missing tools
- `grub.cfg` in the wrong path
- kernel file copied to the wrong ISO path
- wrong architecture flags, such as building 64-bit by mistake
- bad linker script entry symbol
- boot assembly symbol name not matching the linker entry
- kernel not in a GRUB-compatible format

When debugging, always check the pipeline in this order:

1. Did the kernel compile?
2. Did the linker produce a valid `kernel.elf`?
3. Did the ISO contain the right files?
4. Did GRUB try to load the expected path?
5. Did execution actually reach the kernel entry point?

## 15. What “Success” Looks Like

For this phase of ShinOS, success is simple.

You are done when:

- `QEMU` boots the ISO
- `GRUB` loads your kernel
- your own code executes
- you can visibly confirm that execution happened

Nothing more is required yet.

Do not add:

- keyboard input
- memory management
- shell logic
- drivers
- multitasking

Those belong later.

## 16. Practical Build Checklist

Use this checklist when you implement the boot flow:

1. Install compiler, linker, GRUB tools, `xorriso`, and `QEMU`.
2. Create `src/boot.s`.
3. Create `src/kernel.c`.
4. Create `linker.ld`.
5. Create `grub/grub.cfg`.
6. Build `kernel.elf`.
7. Create the ISO folder structure.
8. Copy `kernel.elf` into `iso/boot/`.
9. Copy `grub.cfg` into `iso/boot/grub/`.
10. Run `grub-mkrescue` to build the ISO.
11. Start `QEMU` with that ISO.
12. Confirm that ShinOS code runs.

## 17. Short Mental Model

If you want to remember the whole thing in one sentence:

`Firmware starts GRUB, GRUB loads kernel.elf, kernel entry code jumps into C, ShinOS begins.`

## 18. Next Implementation Milestones

When you start turning this document into code, the next small milestones are:

1. create the folder structure
2. install the required tools
3. write the smallest possible GRUB config
4. write the smallest possible kernel entry point
5. build and boot in `QEMU`

That is the complete minimal boot process for ShinOS.
