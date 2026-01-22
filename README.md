# 🪟 PureAsmWindow

Ventana gráfica creada desde cero en Assembly puro (modo real VGA), sin librerías del sistema.

## 📊 Progreso del Proyecto

### ✅ **Fase 1 - Bootloader en modo texto**
- Bootloader básico que imprime mensaje
- Inicialización del procesador en modo real

### 🎨 **Fase 2 - Modo gráfico VGA 13h** ← ACTUAL
- Cambio a modo gráfico 320x200x256 colores
- Funciones de dibujo: píxeles, rectángulos, gradientes
- Ventana primitiva con bordes y botón
- Efecto 3D básico en botones

### 📋 **Fase 3 - Próximamente**
- Sistema de eventos de teclado
- Múltiples ventanas
- Movimiento y redimensión

## 🛠️ Compilación y Ejecución

```bash
# Instalar dependencias (Ubuntu/Debian)
sudo apt install nasm qemu-system-x86 make

# Compilar y ejecutar
make all

# Solo compilar
make build

# Ejecutar en modo debug
make debug
```

## 🎯 Controles

- **QEMU**: Ctrl+Alt+G para liberar el mouse/teclado
- **Demo**: Presiona cualquier tecla para reiniciar

## 📁 Estructura del Proyecto

```
PureAsmWindow/
├── src/boot.asm      # Código principal (bootloader)
├── Makefile          # Automatización de build
├── README.md         # Documentación
├── .gitignore        # Archivos ignorados por git
└── docs/             # Documentación técnica
```

## 🔧 Tecnologías

- **Ensamblador**: NASM (Netwide Assembler)
- **Emulador**: QEMU (x86_64)
- **Modo**: Real 16-bit (BIOS)
- **Gráficos**: VGA Mode 13h (256 colores)

## 📚 Recursos

- [VGA Hardware Documentation](http://www.osdever.net/FreeVGA/home.htm)
- [NASM Manual](https://nasm.us/doc/)
- [QEMU Documentation](https://www.qemu.org/docs/)

## 📄 Licencia

MIT License - Ver [LICENSE](LICENSE) para más detalles.