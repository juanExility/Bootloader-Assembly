[BITS 16]
[ORG 0x8000]

%define VIDEO_MEM     0xB8000
%define KERN_LOAD_SEG 0x0000
%define KERN_LOAD_OFF 0x100000
%define KERN_LBA      5
%define KERN_SECTORS  32

stage2_entry:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax
    mov sp, 0x7C00

    call enable_a20
    call load_kernel_low
    call enter_unreal_mode
    call copy_kernel_high
    call setup_protected_mode

    jmp 0x08:pm_entry

; ─── A20 Line ───────────────────────────────────────────────────────────────

enable_a20:
    in  al, 0x92
    or  al, 0x02
    and al, 0xFE
    out 0x92, al
    ret

; ─── Disk Load (Int 13h EDD) ────────────────────────────────────────────────

load_kernel_low:
    mov ah, 0x42
    xor dl, dl
    mov si, kern_dap
    int 0x13
    jc .fail
    ret
.fail:
    cli
    hlt

kern_dap:
    db 0x10
    db 0x00
    dw KERN_SECTORS
    dw 0x0000
    dw 0x1000
    dq KERN_LBA

; ─── Unreal Mode ────────────────────────────────────────────────────────────

enter_unreal_mode:
    lgdt [gdt_descriptor]

    mov eax, cr0
    or  al, 0x01
    mov cr0, eax

    mov ax, 0x10
    mov ds, ax

    and al, 0xFE
    mov cr0, eax

    xor ax, ax
    mov ds, ax
    ret

; ─── Copy Kernel to 1MB+ ────────────────────────────────────────────────────

copy_kernel_high:
    mov esi, 0x10000
    mov edi, KERN_LOAD_OFF
    mov ecx, (KERN_SECTORS * 512) / 4
    a32 rep movsd
    ret

; ─── Protected Mode Switch ──────────────────────────────────────────────────

setup_protected_mode:
    lgdt [gdt_descriptor]

    mov eax, cr0
    or  eax, 0x01
    mov cr0, eax
    ret

; ─── GDT ────────────────────────────────────────────────────────────────────

gdt_start:
    dq 0x0000000000000000

gdt_code:
    dw 0xFFFF
    dw 0x0000
    db 0x00
    db 10011010b
    db 11001111b
    db 0x00

gdt_data:
    dw 0xFFFF
    dw 0x0000
    db 0x00
    db 10010010b
    db 11001111b
    db 0x00

gdt_end:

gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start

; ─── Protected Mode Entry ───────────────────────────────────────────────────

[BITS 32]
pm_entry:
    mov ax, 0x10
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax
    mov esp, 0x9FC00

    call clear_screen_pm
    call print_pm_banner

    jmp KERN_LOAD_OFF

clear_screen_pm:
    mov edi, VIDEO_MEM
    mov ecx, 80 * 25
    mov ax, 0x0720
    rep stosw
    ret

print_pm_banner:
    mov esi, pm_msg
    mov edi, VIDEO_MEM
    mov ah, 0x0F
.loop:
    lodsb
    or al, al
    jz .done
    stosw
    jmp .loop
.done:
    ret

pm_msg db "Protected Mode OK -- Jumping to kernel...", 0
