# X86-64 Low-Level Bootloader

A 2-stage custom bootloader written in **x86 Assembly (NASM)**. This project demonstrates how a CPU transitions from BIOS initialization to Protected Mode.

## 🚀 Features
- **2-Stage Design:** Small MBR (Stage 1) that loads a larger Stage 2 from disk.
- **Unreal Mode & A20:** Enables the A20 line and enters Unreal Mode to access 4GB of memory in 16-bit.
- **GDT & Protected Mode:** Implements a Global Descriptor Table and switches the CPU to 32-bit Protected Mode.
- **Disk I/O:** Uses BIOS Interrupt 13h (LBA) for efficient data loading.

## 🛠️ Tech Stack
- **Language:** x86 Assembly (Intel Syntax)
- **Assembler:** NASM
- **Emulator:** QEMU
- **Build Tool:** Make / dd

## 📂 Project Structure
- `boot.asm`: The first 512 bytes (Master Boot Record).
- `stage2.asm`: Handles GDT setup and the jump to Protected Mode.
- `Makefile`: Automates the assembly and disk image creation.

## 💻 How to Run
Ensure you have `nasm` and `qemu-system-x86_64` installed on your Linux system.

```bash
make run

📝 About
This project was developed to explore system architecture, memory management, and how modern operating systems boot from the ground up.
