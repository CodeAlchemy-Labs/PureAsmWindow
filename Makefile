# Makefile para PureAsmWindow
ASM=nasm
EMULATOR=qemu-system-x86_64
IMG=pure_window.bin

all: build run

build:
	@echo "Ensamblando el bootloader..."
	$(ASM) -f bin src/boot.asm -o $(IMG)

run:
	@echo "Ejecutando en QEMU..."
	$(EMULATOR) -drive format=raw,file=$(IMG)

clean:
	rm -f $(IMG)

.PHONY: all build run clean