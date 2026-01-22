; ================================================
; PureAsmWindow - GUI Interactive Assembly
; ================================================
org 0x8000
bits 16

%define ANCHO_PANTALLA  320
%define ALTO_PANTALLA   200
%define ANCHO_VENTANA   220
%define ALTO_VENTANA    140

start:
    ; === INICIALIZACIÓN VIDEO ===
    mov ax, 0x0013          ; Modo gráfico VGA 13h (320x200x8bit)
    int 0x10
    
    ; === INICIALIZAR REGISTROS ===
    mov bp, 50              ; ventana_x en BP
    mov si, 40              ; ventana_y en SI
    
    ; === INICIALIZAR DOUBLE BUFFER ===
    ; Usar segmento extra para buffer: 0x1000
    mov ax, 0x1000
    mov [buffer_seg], ax
    
    ; === BUCLE PRINCIPAL ===
main_loop:
    ; Procesar entrada de teclado
    call check_keyboard
    
    ; Dibujar en buffer
    call draw_scene_to_buffer
    
    ; Copiar buffer a video (sincronizado)
    call copy_buffer_to_video
    
    ; Verificar si debe salir
    cmp byte [debe_salir], 1
    jne main_loop
    
    ; === SALIR ===
    mov ax, 0x0003
    int 0x10
    jmp $

; ================================================
; FUNCIÓN: check_keyboard
; ================================================
check_keyboard:
    mov ah, 0x01
    int 0x16
    jz .done
    
    xor ax, ax
    int 0x16
    
    cmp ah, 0x4B            ; Izquierda
    je .left
    cmp ah, 0x4D            ; Derecha
    je .right
    cmp ah, 0x48            ; Arriba
    je .up
    cmp ah, 0x50            ; Abajo
    je .down
    cmp al, 0x20            ; Espacio
    je .space
    cmp al, 0x1B            ; ESC
    je .esc
    jmp .done
    
.left:
    cmp bp, 0
    jle .done
    sub bp, 5
    jmp .done
    
.right:
    cmp bp, ANCHO_PANTALLA - ANCHO_VENTANA
    jge .done
    add bp, 5
    jmp .done
    
.up:
    cmp si, 0
    jle .done
    sub si, 5
    jmp .done
    
.down:
    cmp si, ALTO_PANTALLA - ALTO_VENTANA
    jge .done
    add si, 5
    jmp .done
    
.space:
    mov al, [boton_color]
    cmp al, 0x04
    je .to_green
    cmp al, 0x02
    je .to_blue
    mov al, 0x04
    jmp .set_col
    
.to_green:
    mov al, 0x02
    jmp .set_col
    
.to_blue:
    mov al, 0x01
    
.set_col:
    mov [boton_color], al
    jmp .done
    
.esc:
    mov byte [debe_salir], 1
    
.done:
    ret

; ================================================
; FUNCIÓN: copy_buffer_to_video
; Copia el buffer de memoria a video sincronizado
; ================================================
copy_buffer_to_video:
    push ax
    push cx
    push dx
    push si
    push di
    push es
    push ds
    
    ; Esperar vsync
    mov dx, 0x3DA
.wait_vsync_loop:
    in al, dx
    test al, 0x08
    jz .wait_vsync_loop
    
    ; Copiar 64000 bytes (320*200)
    mov cx, 0x0FA0         ; 64000 / 256
    mov ax, [buffer_seg]
    mov ds, ax             ; DS = buffer segment
    xor si, si             ; SI = offset 0
    
    mov ax, 0xA000
    mov es, ax             ; ES = video segment
    xor di, di             ; DI = offset 0
    
    mov ax, 256
.copy_loop:
    cmp cx, 0
    je .copy_done
    
    ; Copiar 256 bytes
    mov bx, 256
.copy_inner:
    cmp bx, 0
    je .copy_next_chunk
    
    mov al, [ds:si]
    mov [es:di], al
    
    inc si
    inc di
    dec bx
    jmp .copy_inner
    
.copy_next_chunk:
    dec cx
    jmp .copy_loop
    
.copy_done:
    pop ds
    pop es
    pop di
    pop si
    pop dx
    pop cx
    pop ax
    ret

; ================================================
; FUNCIÓN: draw_scene_to_buffer
; Dibuja en el buffer de memoria (no en video)
; ================================================
draw_scene_to_buffer:
    pusha
    
    ; === LLENAR CON BLANCO ===
    xor bx, bx
.fbuf_y:
    cmp bx, ALTO_PANTALLA
    jge .fbuf_done
    
    xor cx, cx
.fbuf_x:
    cmp cx, ANCHO_PANTALLA
    jge .fbuf_ny
    
    mov dl, 0x0F            ; Blanco
    call draw_pixel_buffer
    
    inc cx
    jmp .fbuf_x
    
.fbuf_ny:
    inc bx
    jmp .fbuf_y
    
.fbuf_done:
    ; === VENTANA ===
    mov cx, bp
    mov bx, si
    mov di, ANCHO_VENTANA
    mov ax, ALTO_VENTANA
    mov dl, 0x01            ; Azul oscuro para borde
    call draw_rect_buffer
    
    ; === INTERIOR ===
    mov cx, bp
    add cx, 2
    mov bx, si
    add bx, 2
    mov di, ANCHO_VENTANA - 4
    mov ax, ALTO_VENTANA - 4
    mov dl, 0x0F            ; Blanco interior
    call draw_rect_buffer
    
    ; === BOTÓN ===
    mov cx, bp
    add cx, 80
    mov bx, si
    add bx, 60
    mov di, 60
    mov ax, 20
    mov dl, [boton_color]
    call draw_rect_buffer
    
    popa
    ret

; ================================================
; FUNCIÓN: draw_rect_buffer
; Dibuja rectángulo en buffer
; ================================================
draw_rect_buffer:
    pusha
    
    mov bp, ax
    
.rbuf_y:
    cmp bp, 0
    jle .rbuf_end
    
    push bx
    push cx
    mov si, di
    
.rbuf_x:
    cmp si, 0
    jle .rbuf_xend
    
    call draw_pixel_buffer
    
    inc cx
    dec si
    jmp .rbuf_x
    
.rbuf_xend:
    pop cx
    pop bx
    
    inc bx
    dec bp
    jmp .rbuf_y
    
.rbuf_end:
    popa
    ret

; ================================================
; FUNCIÓN: draw_pixel_buffer
; Dibuja píxel en buffer (CX=X, BX=Y, DL=color)
; ================================================
draw_pixel_buffer:
    push ax
    push cx
    push dx
    push di
    push es
    
    mov ax, [buffer_seg]
    mov es, ax
    
    mov ax, bx
    mov di, ax
    shl di, 8
    mov ax, bx
    shl ax, 6
    add di, ax
    add di, cx
    
    mov byte [es:di], dl
    
    pop es
    pop di
    pop dx
    pop cx
    pop ax
    ret

; ================================================
; FUNCIÓN: draw_scene
; ================================================
draw_scene:
    pusha
    
    ; === LLENAR CON BLANCO ===
    xor bx, bx
.fill_y:
    cmp bx, ALTO_PANTALLA
    jge .fill_done
    
    xor cx, cx
.fill_x:
    cmp cx, ANCHO_PANTALLA
    jge .fill_ny
    
    mov dl, 0x0F            ; Blanco
    call draw_pixel
    
    inc cx
    jmp .fill_x
    
.fill_ny:
    inc bx
    jmp .fill_y
    
.fill_done:
    ; === VENTANA ===
    mov cx, bp
    mov bx, si
    mov di, ANCHO_VENTANA
    mov ax, ALTO_VENTANA
    mov dl, 0x01            ; Azul oscuro para borde
    call draw_rect
    
    ; === INTERIOR ===
    mov cx, bp
    add cx, 2
    mov bx, si
    add bx, 2
    mov di, ANCHO_VENTANA - 4
    mov ax, ALTO_VENTANA - 4
    mov dl, 0x0F            ; Blanco interior
    call draw_rect
    
    ; === BOTÓN ===
    mov cx, bp
    add cx, 80
    mov bx, si
    add bx, 60
    mov di, 60
    mov ax, 20
    mov dl, [boton_color]
    call draw_rect
    
    popa
    ret

; ================================================
; FUNCIÓN: draw_rect
; CX=X, BX=Y, DI=width, AX=height, DL=color
; ================================================
draw_rect:
    pusha
    
    mov bp, ax
    
.rect_y:
    cmp bp, 0
    jle .rect_end
    
    push bx
    push cx
    mov si, di
    
.rect_x:
    cmp si, 0
    jle .rect_xend
    
    call draw_pixel
    
    inc cx
    dec si
    jmp .rect_x
    
.rect_xend:
    pop cx
    pop bx
    
    inc bx
    dec bp
    jmp .rect_y
    
.rect_end:
    popa
    ret

; ================================================
; FUNCIÓN: draw_pixel
; CX=X, BX=Y, DL=color
; ================================================
draw_pixel:
    push ax
    push cx
    push dx
    push di
    push es
    
    mov ax, 0xA000
    mov es, ax
    
    mov ax, bx
    mov di, ax
    shl di, 8
    mov ax, bx
    shl ax, 6
    add di, ax
    add di, cx
    
    mov byte [es:di], dl
    
    pop es
    pop di
    pop dx
    pop cx
    pop ax
    ret

; ================================================
; VARIABLES
; ================================================
buffer_seg  dw 0x1000      ; Segmento del buffer de doble buffering
boton_color db 0x04        ; Color del botón
debe_salir  db 0           ; Flag de salida

; Rellenar hasta 4KB
times (4096 - ($-$$)) db 0
