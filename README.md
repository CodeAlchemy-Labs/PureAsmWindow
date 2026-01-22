# 🪟 PureAsmWindow

Ventana gráfica interactiva creada desde cero en Assembly puro x86-16 (modo real VGA), sin librerías del sistema. Funciona en **Linux, macOS y Windows**.

## 📊 Características Actuales

### ✅ **Bootloader y Kernel**
- Bootloader en modo real (512 bytes)
- Kernel cargado desde disco (4 KB, 8 sectores)
- Inicialización de modo gráfico VGA 13h (320x200x256 colores)

### 🎨 **Sistema Gráfico**
- Funciones primitivas: píxeles, rectángulos
- Fondo blanco sólido (optimizado sin arcoíris)
- Ventana móvil (220x140 píxeles) con borde azul oscuro
- Botón interactivo con colores dinámicos

### 🎮 **Interactividad**
- **Movimiento**: ↑ ↓ ← → (flechas del teclado)
- **Color botón**: ESPACIO (cicla entre rojo, verde, azul)
- **Salir**: ESC (retorna a modo texto)
- **Suave sin parpadeo**: Double buffering + VSYNC

## 🛠️ Instalación

### **Linux**
```bash
# Ubuntu/Debian
sudo apt update
sudo apt install nasm qemu-system-x86 make

# Fedora/RHEL
sudo dnf install nasm qemu-system-x86 make

# Arch
sudo pacman -S nasm qemu make
```

### **macOS**
```bash
# Usando Homebrew
brew install nasm qemu
```

### **Windows**
```bash
# Usando Chocolatey
choco install nasm qemu

# O descargar manualmente:
# NASM: https://www.nasm.us/download.html
# QEMU: https://www.qemu.org/download/
```

## 🚀 Compilación y Ejecución

```bash
# Clonar el repositorio
git clone https://github.com/CodeWithBotinaOficial/PureAsmWindow.git
cd PureAsmWindow

# Compilar y ejecutar
make all

# Solo compilar
make build

# Ver tamaños de archivos
make size

# Limpiar archivos generados
make clean
```

## 🎮 Controles en QEMU

| Tecla | Acción |
|-------|--------|
| **↑** | Mover ventana hacia arriba |
| **↓** | Mover ventana hacia abajo |
| **←** | Mover ventana hacia la izquierda |
| **→** | Mover ventana hacia la derecha |
| **ESPACIO** | Cambiar color del botón |
| **ESC** | Salir a modo texto |
| **Ctrl+Alt+G** | Liberar mouse/teclado en QEMU |

## 📁 Estructura del Proyecto

```
PureAsmWindow/
├── src/
│   ├── boot.asm          # Bootloader (512 bytes)
│   └── kernel.asm        # Kernel principal (4 KB)
├── Makefile              # Automatización de build
├── README.md             # Este archivo
├── LICENSE               # Licencia MIT 2026
├── .gitignore            # Archivos ignorados por git
└── docs/                 # Documentación técnica
```

## 🔧 Detalles Técnicos

| Aspecto | Especificación |
|--------|----------------|
| **Arquitectura** | x86-16 bits (modo real) |
| **Bootloader** | Org 0x7C00, 512 bytes |
| **Kernel** | Org 0x8000, 4 KB (8 sectores) |
| **Video** | VGA Mode 13h (320x200, 256 colores) |
| **Ensamblador** | NASM (Netwide Assembler) |
| **Emulador** | QEMU x86_64 |
| **Gráficos** | Software rendered (sin aceleración) |
| **Buffer** | Double buffering + VSYNC |

## 🐛 Solución de Problemas

### **QEMU no se abre**
- En Linux: Instala `qemu-system-x86` con tu gestor de paquetes
- En macOS: Usa `brew install qemu`
- En Windows: Descarga de [qemu.org](https://www.qemu.org/download/)

### **Error: "nasm: command not found"**
- Instala NASM según tu SO (ver sección "Instalación")

### **La ventana parpadea**
- Ya está resuelto con double buffering y VSYNC
- Si aún ocurre, tu emulador podría no soportar VSYNC correctamente

## 📚 Recursos Útiles

- [VGA Hardware Documentation](http://www.osdever.net/FreeVGA/home.htm)
- [NASM Manual Oficial](https://nasm.us/doc/)
- [QEMU Official Docs](https://www.qemu.org/docs/)
- [OSDev.org x86 Architecture](https://wiki.osdev.org/X86-64)

## 📄 Licencia

MIT License © 2026 CodeWithBotinaOficial

Ver archivo [LICENSE](LICENSE) para detalles completos.