; boot.asm - Fase 1: Bootloader en Modo Real
org 0x7C00          ; Dirección estándar donde la BIOS carga el bootloader
bits 16             ; Empezamos en modo real de 16 bits

start:
    ; Configurar segmento de datos
    mov ax, 0
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00  ; Pila justo debajo del bootloader

    ; Limpiar pantalla (interrupción de la BIOS)
    mov ah, 0x06    ; Función "scroll window up"
    mov al, 0x00    ; Borrar toda la ventana
    mov bh, 0x07    ; Atributo: gris claro sobre negro
    mov cx, 0x0000  ; Esquina superior izquierda (0,0)
    mov dx, 0x184F  ; Esquina inferior derecha (24,79) en 80x25
    int 0x10

    ; Configurar cursor en la posición (0,0)
    mov ah, 0x02
    mov bh, 0x00    ; Página número 0
    mov dh, 0x00    ; Fila 0
    mov dl, 0x00    ; Columna 0
    int 0x10

    ; Imprimir mensaje
    mov si, msg     ; Cargar dirección del mensaje en SI
    call print_string

    ; Poner el procesador en loop infinito
    cli             ; Deshabilitar interrupciones
    hlt             ; Detener CPU

; ===== Subrutina: Imprimir Cadena =====
print_string:
    lodsb           ; Cargar byte desde [SI] en AL e incrementar SI
    or al, al       ; ¿AL es cero (fin de cadena)?
    jz .done        ; Si es cero, terminar
    mov ah, 0x0E    ; Función BIOS "teletype output"
    mov bh, 0x00    ; Página 0
    int 0x10        ; Llamar a la interrupción de video
    jmp print_string ; Repetir
    .done:
    ret

; Datos del programa
msg db '[FASE 1] Bootloader activado! Proyecto PureAsmWindow.', 0x0D, 0x0A, 0x0D, 0x0A, 'Siguiente paso: Modo grafico VGA.', 0

; Rellenar con ceros y firma de bootloader
times 510-($-$$) db 0
dw 0xAA55          ; Firma mágica de 2 bytes