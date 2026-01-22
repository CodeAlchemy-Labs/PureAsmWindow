# 🤝 Guía de Contribución

¡Gracias por tu interés en contribuir a PureAsmWindow! Este documento explica cómo hacerlo.

## 📋 Antes de Empezar

1. **Fork el repositorio** en GitHub
2. **Clona tu fork** localmente:
   ```bash
   git clone https://github.com/TU_USUARIO/PureAsmWindow.git
   cd PureAsmWindow
   ```

3. **Crea una rama** para tu feature:
   ```bash
   git checkout -b feature/mi-feature
   ```

## 🛠️ Requisitos de Desarrollo

- NASM 2.14+
- QEMU 4.0+
- GNU Make
- Git

Instala según tu SO (ver README.md).

## 📝 Estilo de Código Assembly

### Convenciones Generales
- **Indentación**: 4 espacios
- **Comentarios**: Español o inglés (sé consistente)
- **Funciones**: Documentar con `; FUNCIÓN: nombre`
- **Labels**: Usar snake_case para públicos, `.local_label` para locales

### Ejemplo de Función
```asm
; ================================================
; FUNCIÓN: my_function
; Descripción breve
; Registros: CX=entrada, DX=salida
; ================================================
my_function:
    push ax
    push bx
    
    ; Código aquí
    
    pop bx
    pop ax
    ret
```

### Convenciones de Registros
- **BP, SI**: Variables de posición (ventana)
- **CX**: X (coordenada horizontal)
- **BX**: Y (coordenada vertical)
- **DL**: Color o parámetro
- **DI**: Ancho
- **AX**: Alto o temporal

## 🧪 Testing

Antes de hacer push:

1. **Compila sin errores**:
   ```bash
   make clean
   make build
   ```

2. **Prueba en QEMU**:
   ```bash
   make all
   ```

3. **Verifica tamaños**:
   ```bash
   make size
   # Bootloader: 512 bytes
   # Kernel: 4096 bytes (máximo)
   ```

## 📤 Enviar un Pull Request

1. **Pushea tu rama**:
   ```bash
   git push origin feature/mi-feature
   ```

2. **Abre un PR** en GitHub con:
   - Título descriptivo
   - Descripción del cambio
   - Cómo testear la feature
   - Cualquier limitación o nota

## 🐛 Reportar Bugs

Si encuentras un bug, abre un issue con:
- Descripción clara del problema
- Pasos para reproducir
- SO y versión de QEMU/NASM
- Screenshots o logs si es relevante

## 📚 Documentación

- Actualiza README.md si cambias comportamiento
- Comenta código complejo
- Documenta nuevas funciones Assembly

## ⚖️ Licencia

Al contribuir, aceptas que tu código se licencia bajo MIT License (2026 CodeWithBotinaOficial).

## 🙏 Preguntas

- Abre una Discussion en GitHub
- Contacta con los maintainers

¡Gracias por contribuir! 🎉
