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

    ; Mensaje de carga
    mov si, loading_msg
    call print_string

    ; Cargar kernel.bin (8 sectores = 4KB)
    mov ah, 0x02        ; Leer sectores
    mov al, 8           ; Sectores a leer
    mov ch, 0           ; Cilindro 0
    mov cl, 2           ; Sector 2 (después del bootloader)
    mov dh, 0           ; Cabeza 0
    mov dl, 0x80        ; Disco duro
    mov bx, 0x8000      ; Cargar en 0x8000 (128KB)
    int 0x13
    jc disk_error

    ; Saltar al kernel
    jmp 0x8000

disk_error:
    mov si, error_msg
    call print_string
    jmp $

print_string:
    lodsb
    or al, al
    jz .done
    mov ah, 0x0E
    int 0x10
    jmp print_string
.done:
    ret

loading_msg db "Cargando PureAsmWindow...", 0x0D, 0x0A, 0
error_msg db "Error de disco!", 0

; Rellenar a 510 bytes + firma
times 510-($-$$) db 0
dw 0xAA55