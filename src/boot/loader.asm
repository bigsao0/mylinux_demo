[org 0x1000]

    dw 0x7788

    mov si, message
    call print

    detect_memory:
        xor eax, eax
        xor ebx, ebx
        mov es, ax
        mov di, ards_buffer
        mov edx, 0x534d4150
    .next:
        mov eax, 0xe820
        mov ecx, 20
        int 0x15
        jc error
        inc dword [ards_count]
        add di, 20
        cmp ebx, 0
        jnz .next

    prepare_protected_mode:
        cli
        in al, 0x92
        or al, 0b10
        out 0x92, al
        lgdt [gdt_pointer]
        mov eax, cr0
        or eax, 1
        mov cr0, eax
        jmp code_selector:protected_mode

    gdt_pointer:
        dw (gdt_end - gdt_start) - 1
        dd gdt_start
    gdt_start:
        dq 0
    gdt_code:
        dw memory_limit & 0xffff
        dw memory_base & 0xffff
        db (memory_base >> 16) & 0xff
        db 0b1_00_1_1010
        db 0b1_1_0_0_0000 | ((memory_limit >> 16) & 0xf)
        db (memory_base >> 24) & 0xff
    gdt_data:
        dw memory_limit & 0xffff
        dw memory_base & 0xffff
        db (memory_base >> 16) & 0xff
        db 0b1_00_1_0010
        db 0b1_1_0_0_0000 | ((memory_limit >> 16) & 0xf)
        db (memory_base >> 24) & 0xff
    gdt_end:

    memory_base equ 0
    memory_limit equ (4096 * 1024 * 1024) / 4096 - 1

    code_selector equ (1 << 3)
    data_selector equ (2 << 3)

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
        db "detect error!!!", 13, 10, 0

    message:
        db "hello loader!!!", 13, 10, 0

    [bits 32]
    protected_mode:
        mov ax, data_selector
        mov es, ax
        mov ds, ax
        mov fs, ax
        mov gs, ax
        mov ss, ax
        mov esp, 0x10000

        mov bl, 200
        mov ecx, 10
        mov edi, 0x10000
        call read_disk
        jmp code_selector:0x10000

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

    ards_count:
        dd 0
    ards_buffer: