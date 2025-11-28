; ApertureOS ASM - tiny real-mode “OS shell” in one boot sector

BITS 16
org 0x7C00

start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    sti

; ---------- clear screen & set text mode ----------
    mov ax, 0x0003        ; text mode 80x25 color
    int 0x10

; ---------- banner ----------
    call print_newline
    mov si, msg_title
    call print_str

    call print_newline
    mov si, msg_ok
    call print_str

; ---------- main command loop ----------
main_loop:
    call print_newline
    mov si, msg_prompt
    call print_str

    ; wait for key
    xor ah, ah
    int 0x16          ; BIOS keyboard: AL = ASCII

    ; echo the key so user sees it
    mov ah, 0x0E
    int 0x10

    ; handle commands
    cmp al, 'h'
    je cmd_help
    cmp al, 'H'
    je cmd_help

    cmp al, 'c'
    je cmd_clear
    cmp al, 'C'
    je cmd_clear

    cmp al, 'r'
    je cmd_reboot
    cmp al, 'R'
    je cmd_reboot

    ; unknown key -> message
    call print_newline
    mov si, msg_unknown
    call print_str
    jmp main_loop

; ---------- commands ----------

cmd_help:
    call print_newline
    mov si, msg_help1
    call print_str
    call print_newline
    mov si, msg_help2
    call print_str
    call print_newline
    mov si, msg_help3
    call print_str
    jmp main_loop

cmd_clear:
    mov ax, 0x0003
    int 0x10
    call print_newline
    mov si, msg_title
    call print_str
    call print_newline
    mov si, msg_ok
    call print_str
    jmp main_loop

cmd_reboot:
    ; tiny “reboot”: jump to BIOS reset vector
    jmp 0xFFFF:0x0000

; ---------- helper routines ----------

print_newline:
    mov ah, 0x0E
    mov al, 0x0D       ; CR
    int 0x10
    mov al, 0x0A       ; LF
    int 0x10
    ret

print_str:
    ; DS:SI -> 0-terminated string
.next:
    lodsb
    cmp al, 0
    je .done
    mov ah, 0x0E
    int 0x10
    jmp .next
.done:
    ret

; ---------- strings ----------

msg_title db 'ApertureOS ASM: real-mode boot OK!', 0
msg_ok    db 'Kernel stub loaded. Welcome, Pavel.', 0
msg_prompt db 'ApertureOS> (h=help, c=clear, r=reboot) ', 0
msg_help1 db 'ApertureOS ASM mini-shell commands:', 0
msg_help2 db '  h - show this help', 0
msg_help3 db '  c - clear screen, redraw banner  |  r - reboot', 0
msg_unknown db 'Unknown command. Press h for help.', 0

; ---------- bootsector padding ----------
times 510 - ($ - $$) db 0
dw 0xAA55

