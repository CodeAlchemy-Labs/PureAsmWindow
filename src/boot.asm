; ================================================
; PureAsmWindow - Fase 2: Modo Gráfico VGA 13h
; ================================================
org 0x7C00
bits 16

start:
    ; === INICIALIZACIÓN ===
    cli                     ; Deshabilitar interrupciones
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00          ; Pila debajo del bootloader
    sti                     ; Rehabilitar interrupciones

    ; === CAMBIO A MODO GRÁFICO 13h ===
    mov ax, 0x0013          ; AH=00 (Set video mode), AL=13h (320x200x256)
    int 0x10                ; Llamar a BIOS

    ; === DIBUJAR ELEMENTOS DE PRUEBA ===
    
    ; 1. Fondo degradado (azul -> negro)
    mov cx, 0               ; X inicial
    mov bx, 0               ; Y inicial
    mov si, 320             ; Ancho completo
    mov di, 200             ; Alto completo
    mov dl, 0x01            ; Color base (azul)
    call draw_gradient

    ; 2. "Ventana" central (bordes blancos, fondo gris)
    mov cx, 50              ; X ventana
    mov bx, 30              ; Y ventana
    mov si, 220             ; Ancho ventana
    mov di, 140             ; Alto ventana
    mov dl, 0x0F            ; Color blanco (borde)
    call draw_window

    ; 3. "Botón" en la ventana
    mov cx, 130             ; X botón
    mov bx, 100             ; Y botón
    mov si, 60              ; Ancho botón
    mov di, 20              ; Alto botón
    mov dl, 0x04            ; Color rojo
    call draw_button

    ; === ESPERAR TECLA Y REINICIAR ===
    mov si, msg_press_key
    call print_string

    ; Esperar tecla (BIOS int 16h)
    mov ah, 0x00
    int 0x16

    ; Reiniciar al modo texto 03h
    mov ax, 0x0003
    int 0x10

    ; Mensaje de salida
    mov si, msg_rebooting
    call print_string

    ; Esperar 2 segundos (aproximadamente)
    mov cx, 0x001E
    mov dx, 0x8480
    mov ah, 0x86
    int 0x15

    ; Reinicio suave (int 19h)
    int 0x19

; ------------------------------------------------------------
; FUNCIÓN: draw_pixel
; CX = X (0-319), BX = Y (0-199), DL = color (0-255)
; ------------------------------------------------------------
draw_pixel:
    pusha
    push es
    
    ; Calcular offset: Y * 320 + X
    mov ax, 0xA000          ; Segmento de video VGA
    mov es, ax
    mov ax, bx              ; AX = Y
    mov di, 320
    mul di                  ; DX:AX = Y * 320
    add ax, cx              ; + X
    mov di, ax
    
    ; Escribir pixel (evitar desbordamiento)
    cmp cx, 320
    jae .skip
    cmp bx, 200
    jae .skip
    mov [es:di], dl
    
.skip:
    pop es
    popa
    ret

; ------------------------------------------------------------
; FUNCIÓN: draw_rect (rectángulo relleno)
; CX = X, BX = Y, SI = ancho, DI = alto, DL = color
; ------------------------------------------------------------
draw_rect:
    pusha
    mov bp, bx              ; Guardar Y inicial
    add di, bx              ; DI = Y final
    
.y_loop:
    cmp bx, di
    jge .end_y
    push cx                 ; Guardar X inicial
    push si                 ; Guardar ancho
    
.x_loop:
    cmp si, 0
    jle .end_x
    call draw_pixel
    inc cx
    dec si
    jmp .x_loop
    
.end_x:
    pop si                  ; Restaurar ancho
    pop cx                  ; Restaurar X inicial
    inc bx                  ; Siguiente fila
    jmp .y_loop
    
.end_y:
    mov bx, bp              ; Restaurar Y original
    popa
    ret

; ------------------------------------------------------------
; FUNCIÓN: draw_gradient (fondo degradado)
; CX, BX = coordenadas, SI = ancho, DI = alto, DL = color base
; ------------------------------------------------------------
draw_gradient:
    pusha
    mov bp, bx              ; Guardar Y inicial
    
.gradient_y:
    cmp bx, di
    jge .gradient_end
    
    ; Calcular color basado en Y
    push dx
    mov ax, bx
    sub ax, bp              ; AX = Y actual - Y inicial
    shr ax, 1               ; Dividir por 2 para degradado suave
    add dl, al              ; Modificar componente azul
    pop dx
    
    push cx
    push si
    push bx
    
    ; Dibujar línea horizontal completa
    mov ax, cx              ; AX = X inicial
    add ax, si              ; AX = X final
    mov si, ax              ; SI = X final para loop
    
.horizontal_line:
    cmp cx, si
    jge .line_end
    call draw_pixel
    inc cx
    jmp .horizontal_line
    
.line_end:
    pop bx
    pop si
    pop cx
    inc bx
    jmp .gradient_y
    
.gradient_end:
    popa
    ret

; ------------------------------------------------------------
; FUNCIÓN: draw_window (ventana con borde y fondo)
; CX, BX = coordenadas, SI = ancho, DI = alto, DL = color borde
; ------------------------------------------------------------
draw_window:
    pusha
    
    ; 1. Borde exterior (rectángulo sin rellenar)
    push dx
    call draw_rect_border
    pop dx
    
    ; 2. Fondo interior (gris)
    push dx
    mov dl, 0x08            ; Color gris oscuro
    inc cx                  ; X interior
    inc bx                  ; Y interior
    sub si, 2               ; Ancho interior
    sub di, 2               ; Alto interior
    call draw_rect
    pop dx
    
    ; 3. Barra de título (azul)
    pusha
    mov dl, 0x01            ; Azul
    mov ax, bx
    sub ax, 12              ; Barra de título más arriba
    mov bx, ax
    mov di, 10              ; Alto barra
    call draw_rect
    popa
    
    ; 4. Texto en barra de título (simulado con píxeles)
    pusha
    mov dl, 0x0F            ; Blanco
    add cx, 10              ; Offset X texto
    mov bx, 25              ; Y texto
    call draw_text_W
    popa
    
    popa
    ret

; ------------------------------------------------------------
; FUNCIÓN: draw_rect_border (solo bordes)
; CX, BX = coordenadas, SI = ancho, DI = alto, DL = color
; ------------------------------------------------------------
draw_rect_border:
    pusha
    
    ; Línea superior
    push cx
    push bx
    mov di, 1               ; Alto = 1 (línea)
    call draw_rect
    pop bx
    pop cx
    
    ; Línea inferior
    push cx
    mov ax, bx
    add ax, di
    dec ax                  ; Y final - 1
    mov bx, ax
    call draw_rect
    pop cx
    
    ; Línea izquierda
    push bx
    mov si, 1               ; Ancho = 1
    call draw_rect
    pop bx
    
    ; Línea derecha
    push bx
    mov ax, cx
    add ax, si
    dec ax                  ; X final - 1
    mov cx, ax
    call draw_rect
    pop bx
    
    popa
    ret

; ------------------------------------------------------------
; FUNCIÓN: draw_button (botón 3D)
; CX, BX = coordenadas, SI = ancho, DI = alto, DL = color base
; ------------------------------------------------------------
draw_button:
    pusha
    
    ; 1. Fondo del botón
    call draw_rect
    
    ; 2. Borde superior/izquierdo (claro)
    push dx
    add dl, 0x08            ; Color más claro
    mov bp, di              ; Guardar alto
    mov di, 1               ; Solo línea
    call draw_rect_border
    pop dx
    
    ; 3. Borde inferior/derecho (oscuro)
    push dx
    sub dl, 0x08            ; Color más oscuro
    mov di, bp              ; Restaurar alto
    ; Ajustar coordenadas para borde interior
    inc cx
    inc bx
    sub si, 2
    sub di, 2
    call draw_rect_border
    pop dx
    
    popa
    ret

; ------------------------------------------------------------
; FUNCIÓN: draw_text_W (dibuja una "W" simple)
; CX, BX = posición, DL = color
; ------------------------------------------------------------
draw_text_W:
    pusha
    ; Patrón simple de píxeles para una "W"
    mov bp, 0               ; Contador de patrón
    
.text_loop:
    cmp bp, 25              ; 5x5 patrón
    jge .text_end
    
    ; Calcular coordenadas relativas
    mov ax, bp
    mov di, 5
    xor dx, dx
    div di                  ; AX = Y rel, DX = X rel
    
    ; Solo dibujar píxeles específicos
    cmp ax, 0               ; Fila 0
    je .draw_pixel
    cmp ax, 4               ; Fila 4
    je .draw_pixel
    cmp dx, 0               ; Columna 0
    je .draw_pixel
    cmp dx, 4               ; Columna 4
    je .draw_pixel
    cmp ax, 2               ; Fila 2, columna 2
    jne .next_pixel
    cmp dx, 2
    jne .next_pixel
    
.draw_pixel:
    push cx
    push bx
    add cx, dx              ; X absoluta
    add bx, ax              ; Y absoluta
    mov dl, 0x0F            ; Color blanco
    call draw_pixel
    pop bx
    pop cx
    
.next_pixel:
    inc bp
    jmp .text_loop
    
.text_end:
    popa
    ret

; ------------------------------------------------------------
; FUNCIÓN: print_string (modo texto - para mensajes)
; SI = puntero a string terminado en 0
; ------------------------------------------------------------
print_string:
    pusha
    mov ah, 0x0E            ; BIOS teletype
    mov bh, 0x00            ; Página 0
    mov bl, 0x07            ; Color gris claro
    
.loop:
    lodsb                   ; Cargar byte [SI] -> AL
    test al, al
    jz .done
    int 0x10
    jmp .loop
    
.done:
    popa
    ret

; ------------------------------------------------------------
; MENSAJES
; ------------------------------------------------------------
msg_press_key   db 0x0D, 0x0A, 'Presiona cualquier tecla para volver a modo texto...', 0
msg_rebooting   db 0x0D, 0x0A, 'Reiniciando para el proximo boot...', 0x0D, 0x0A, 0

; ------------------------------------------------------------
; FIRMA DE BOOTLOADER
; ------------------------------------------------------------
times 510-($-$$) db 0
dw 0xAA55