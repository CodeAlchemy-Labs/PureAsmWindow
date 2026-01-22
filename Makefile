# Makefile para PureAsmWindow - Fase 3
ASM=nasm
EMULATOR=qemu-system-x86_64
BOOT_BIN=boot.bin
KERNEL_BIN=kernel.bin
IMG=pure_window.img
FLAGS=-f bin

all: clean build run

build:
	@echo "Ensamblando bootloader..."
	$(ASM) $(FLAGS) src/boot.asm -o $(BOOT_BIN)
	@echo "Ensamblando kernel (Fase 3: Interactivo)..."
	$(ASM) $(FLAGS) src/kernel.asm -o $(KERNEL_BIN)
	@echo "Creando imagen de disco..."
	dd if=/dev/zero of=$(IMG) bs=512 count=2880 2>/dev/null
	dd if=$(BOOT_BIN) of=$(IMG) conv=notrunc 2>/dev/null
	dd if=$(KERNEL_BIN) of=$(IMG) seek=1 conv=notrunc 2>/dev/null
	@echo "Imagen creada: $(IMG) ($$(stat -c%s $(IMG)) bytes)"

run:
	@echo "Ejecutando en QEMU..."
	$(EMULATOR) -drive format=raw,file=$(IMG) -display sdl,gl=off

debug:
	@echo "Ejecutando en modo debug (conectar con gdb)..."
	$(EMULATOR) -drive format=raw,file=$(IMG) -s -S &

clean:
	rm -f $(BOOT_BIN) $(KERNEL_BIN) $(IMG)

size:
	@echo "=== Tamaños de los archivos ==="
	@[ -f $(BOOT_BIN) ] && echo "Bootloader: $$(stat -c%s $(BOOT_BIN)) bytes" || true
	@[ -f $(KERNEL_BIN) ] && echo "Kernel: $$(stat -c%s $(KERNEL_BIN)) bytes" || true

.PHONY: all build run debug clean size