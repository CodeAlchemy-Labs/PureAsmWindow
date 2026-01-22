# Makefile para PureAsmWindow - Fase 2
ASM=nasm
EMULATOR=qemu-system-x86_64
IMG=pure_window.bin
FLAGS=-f bin
QEMU_FLAGS=-drive format=raw,file=$(IMG) -monitor stdio

all: build run

build:
	@echo "Ensamblando bootloader (Fase 2: Modo Grafico)..."
	$(ASM) $(FLAGS) src/boot.asm -o $(IMG)
	@echo "Tamaño de la imagen: $$(stat -c%s $(IMG)) bytes"

run:
	@echo "Ejecutando en QEMU (Ctrl+Alt+G para salir)..."
	$(EMULATOR) $(QEMU_FLAGS)

debug:
	@echo "Iniciando en modo debug..."
	$(EMULATOR) $(QEMU_FLAGS) -s -S &

clean:
	rm -f $(IMG) *.o *.lst

info:
	@echo "=== PureAsmWindow Fase 2 ==="
	@echo "Modo: VGA 13h (320x200, 256 colores)"
	@echo "Contenido: Ventana con degradado, boton y texto"
	@echo "Make targets: all, build, run, debug, clean"

.PHONY: all build run debug clean info