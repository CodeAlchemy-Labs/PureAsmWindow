# Makefile para bootloader de dos etapas
ASM=nasm
EMULATOR=qemu-system-x86_64
BOOT_BIN=boot.bin
KERNEL_BIN=kernel.bin
IMG=pure_window.img

all: clean build run

build:
	@echo "Ensamblando bootloader..."
	$(ASM) -f bin src/boot.asm -o $(BOOT_BIN)
	@echo "Ensamblando kernel..."
	$(ASM) -f bin src/kernel.asm -o $(KERNEL_BIN)
	@echo "Creando imagen de disco..."
	dd if=/dev/zero of=$(IMG) bs=512 count=2880
	dd if=$(BOOT_BIN) of=$(IMG) conv=notrunc
	dd if=$(KERNEL_BIN) of=$(IMG) seek=1 conv=notrunc

run:
	@echo "Ejecutando en QEMU..."
	$(EMULATOR) -drive format=raw,file=$(IMG) -monitor stdio

clean:
	rm -f $(BOOT_BIN) $(KERNEL_BIN) $(IMG)

.PHONY: all build run clean