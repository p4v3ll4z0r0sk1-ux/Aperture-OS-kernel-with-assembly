[BITS 32]

protected_mode_main:
    mov eax, 0x0F00A0    ; white text on black bg
    mov edi, 0xB8000
    mov ecx, 40          ; print 40 characters

print_loop:
    mov word [edi], ax   ; write character + color
    add edi, 2
    loop print_loop

hang:
    jmp hang

