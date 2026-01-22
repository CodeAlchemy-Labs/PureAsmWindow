; kernel.asm - Código gráfico optimizado
org 0x8000
bits 16

start:
    ; Entrar al modo gráfico 13h
    mov ax, 0x0013
    int 0x10

    ; ===== DIBUJAR ELEMENTOS =====
    
    ; 1. Fondo simple (azul sólido)
    mov cx, 0
    mov bx, 0
    mov si, 320
    mov di, 200
    mov dl, 0x01        ; Azul
    call draw_rect

    ; 2. Ventana principal
    mov cx, 50
    mov bx, 30
    mov si, 220
    mov di, 140
    mov dl, 0x0F        ; Blanco
    call draw_window_frame

    ; 3. Botón simple
    mov cx, 130
    mov bx, 100
    mov si, 60
    mov di, 20
    mov dl, 0x04        ; Rojo
    call draw_rect

    ; Esperar tecla
    xor ah, ah
    int 0x16

    ; Volver a modo texto
    mov ax, 0x0003
    int 0x10

    ; Mensaje final
    mov si, done_msg
    call print_string

    ; Fin
    cli
    hlt

; ===== FUNCIONES OPTIMIZADAS =====

; DL = color, CX = X, BX = Y
draw_pixel:
    pusha
    push es
    mov ax, 0xA000
    mov es, ax
    mov ax, bx
    mov di, 320
    mul di
    add ax, cx
    mov di, ax
    mov [es:di], dl
    pop es
    popa
    ret

; CX=X, BX=Y, SI=ancho, DI=alto, DL=color
draw_rect:
    pusha
    mov bp, di          ; Guardar alto
.rect_y:
    push cx
    push si
.rect_x:
    call draw_pixel
    inc cx
    dec si
    jnz .rect_x
    pop si
    pop cx
    inc bx
    dec bp
    jnz .rect_y
    popa
    ret

; Ventana con borde (sin relleno)
draw_window_frame:
    pusha
    ; Borde superior
    mov di, 1
    call draw_rect
    
    ; Borde inferior
    push bx
    add bx, 139         ; Y + alto - 1
    call draw_rect
    pop bx
    
    ; Borde izquierdo
    push si
    mov si, 1
    call draw_rect
    pop si
    
    ; Borde derecho
    push cx
    add cx, 219         ; X + ancho - 1
    call draw_rect
    pop cx
    popa
    ret

print_string:
    mov ah, 0x0E
.print_loop:
    lodsb
    test al, al
    jz .done
    int 0x10
    jmp .print_loop
.done:
    ret

done_msg db 0x0D, 0x0A, "Demo completada. Reinicia para ver de nuevo.", 0