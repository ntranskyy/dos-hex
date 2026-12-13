; SPDX-License-Identifier: MIT
; Copyright (C) 2026 Nick Transkyy


org 0x100
    mov si, 0x81
    mov cl, [0x80]
    xor ch, ch
    test cx, cx
    jz usage
   ;jcxz usage
skip:
    lodsb
    cmp al, ' '
    je skip
    dec si
    mov [fname], si
    mov di, si
trim:
    lodsb
    cmp al, 13
    je cut
    inc di
    jmp trim
cut:
    mov byte [di], 0
    mov dx, [fname]
    mov ax, 0x3d00
    int 0x21
    jc nope
    mov [handle], ax
    xor bp, bp
read:
    mov ah, 0x3f
    mov bx, [handle]
    mov cx, 16
    mov dx, dbuf
    int 0x21
    jc nope
    test ax, ax
    jz done
    mov [cnt], ax
    mov ax, bp
    call hexw
    mov al, ':'
    call putc
    call space
    xor si, si
hloop:
    cmp si, [cnt]
    jae hdone
    mov al, [dbuf+si]
    call hexb
    call space
    inc si
    jmp hloop
hdone:
    mov cx, 16
    sub cx, [cnt]
    jcxz aloop
pad:
    call space
    call space
    call space
    loop pad
aloop:
    call space
    mov al, '|'
    call putc
    xor si, si
    cmp si, [cnt]
    jae adone
aprint:
    mov al, [dbuf+si]
    cmp al, 32
    jb dot
    cmp al, 126
    ja dot
    jmp aput
dot:
    mov al, '.'
aput:
    call putc
    inc si
    cmp si, [cnt]
    jb aprint
adone:
    mov al, '|'
    call putc
    mov al, 13
    call putc
    mov al, 10
    call putc
    add bp, 16
    jmp read
done:
    mov ah, 0x3e
    mov bx, [handle]
    int 0x21
    mov ax, 0x4c00
    int 0x21
putc:
    mov ah, 2
    mov dl, al
    int 0x21
    ret
space:
    mov al, ' '
    jmp putc
hexb:
    push ax
    shr al, 4
    call nib
    pop ax
    and al, 15
    jmp nib
nib:
    add al, '0'
    cmp al, '9'
    jbe out
    add al, 7           ; gap between 9 and A
out:
    jmp putc
hexw:
    push ax
    mov al, ah
    call hexb
    pop ax
    jmp hexb
usage:
    mov dx, msg
    jmp err
nope:
    mov dx, bad
err:
    mov ah, 9
    int 0x21
    mov ax, 0x4c01
    int 0x21
msg db 'usage: hex file', 13, 10, '$'
bad db 'error', 13, 10, '$'
fname  dw 0
handle dw 0
cnt    dw 0
dbuf   times 16 db 0
