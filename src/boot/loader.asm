[org 0x1000]

    dw 0x7788

    mov si, message
    call print
    jmp $

    print:
        mov ah, 0x0e
        mov bx, 15
    .loop:
        mov al, [si]
        cmp al, 0
        jz .done
        int 0x10
        inc si
        jmp .loop
    .done:
        ret

    message:
        db "hello loader!!!", 13, 10, 0