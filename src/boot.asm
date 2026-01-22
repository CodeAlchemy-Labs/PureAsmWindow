; boot.asm - Carga y ejecuta kernel.bin desde el disco
org 0x7C00
bits 16

start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    sti

    ; Cargar kernel.bin (8 sectores)
    mov ah, 0x02        ; Leer sectores
    mov al, 8           ; Sectores a leer
    mov ch, 0           ; Cilindro 0
    mov cl, 2           ; Sector 2
    mov dh, 0           ; Cabeza 0
    mov dl, 0x80        ; Disco duro
    mov bx, 0x8000      ; Cargar en 0x8000
    int 0x13
    
    ; Saltar al kernel
    jmp 0x0800:0x0000

; Rellenar a 510 bytes + firma
times 510-($-$$) db 0
dw 0xAA55