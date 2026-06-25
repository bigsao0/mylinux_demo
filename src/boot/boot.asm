[org 0x7c00]

    mov ax, 3
    int 0x10

    mov ax, 0
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7c00

    mov si, message
    call print

    mov bl, 4
    mov ecx, 2
    mov edi, 0x1000
    call read_disk
    cmp word [0x1000], 0x7788
    jnz error
    jmp 0:0x1002

    read_disk:
        mov dx, 0x1f2
        mov al, bl
        out dx, al

        mov dx, 0x1f3
        mov al, cl
        out dx, al

        mov dx, 0x1f4
        shr ecx, 8
        mov al, cl
        out dx, al

        mov dx, 0x1f5
        shr ecx, 8
        mov al, cl
        out dx, al

        mov dx, 0x1f6
        shr ecx, 8
        and cl, 0b0000_1111
        or cl, 0b1110_0000
        mov al, cl
        out dx, al

        mov dx, 0x1f7
        mov al, 0x20
        out dx, al

        xor ecx, ecx
        mov cl, bl
        .read_sect:
            push ecx
            call .wait
            call .read_one_sect
            pop ecx
            loop .read_sect
            ret

        .wait:
            mov dx, 0x1f7
            in al, dx
            and al, 0b1000_1000
            cmp al, 0b0000_1000
            jnz .wait
            ret

        .read_one_sect:
            mov cx, 256
            .read_word:
                mov dx, 0x1f0
                in ax, dx
                mov word [edi], ax
                add edi, 2
                loop .read_word
            ret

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

    error:
        mov si, err_msg
        call print
        hlt

    err_msg:
        db "load error!!!", 13, 10, 0

    message:
        db "hello boot!!!", 13, 10, 0

    times 510 - ($ - $$) db 0

    db 0x55, 0xaa