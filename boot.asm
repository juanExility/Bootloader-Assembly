[BITS 16]
[ORG 0x7C00]

%define STAGE2_LOAD_SEG   0x0000
%define STAGE2_LOAD_OFF   0x8000
%define STAGE2_SECTORS    4
%define STAGE2_LBA        1

start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    sti

    mov [boot_drive], dl

    mov si, msg_loading
    call print_string

    call load_stage2

    jmp STAGE2_LOAD_SEG:STAGE2_LOAD_OFF

load_stage2:
    mov ah, 0x42
    mov dl, [boot_drive]
    mov si, dap
    int 0x13
    jc disk_error
    ret

disk_error:
    mov si, msg_disk_err
    call print_string
    cli
    hlt

print_string:
    lodsb
    or al, al
    jz .done
    mov ah, 0x0E
    mov bh, 0x00
    int 0x10
    jmp print_string
.done:
    ret

msg_loading  db "Loading stage 2...", 0x0D, 0x0A, 0
msg_disk_err db "Disk read error!", 0x0D, 0x0A, 0
boot_drive   db 0

dap:
    db 0x10
    db 0x00
    dw STAGE2_SECTORS
    dw STAGE2_LOAD_OFF
    dw STAGE2_LOAD_SEG
    dq STAGE2_LBA

times 510-($-$$) db 0
dw 0xAA55
