SDK_PREFIX ?= arm-none-eabi-
CC := $(SDK_PREFIX)gcc
OBJCOPY := $(SDK_PREFIX)objcopy
QEMU := qemu-system-gnuarmeclipse

BOARD ?= STM32F4-Discovery
MCU ?= STM32F407VG
TARGET ?= firmware
CPU_CC ?= cortex-m4
TCP_ADDR ?= 1234

CFLAGS := -O0 -g3 -Wall
LDFLAGS := -Wall --specs=nosys.specs -nostdlib -lgcc

SOBJS := start.o print.o bootloader.o

.PHONY: all clean qemu_run qemu target

all: target

target: kernel.bin $(TARGET).elf $(TARGET).bin

start.o: start.S
	$(CC) -x assembler-with-cpp $(CFLAGS) -mcpu=$(CPU_CC) -mthumb -c -o $@ $<

print.o: print.S
	$(CC) -x assembler-with-cpp $(CFLAGS) -mcpu=$(CPU_CC) -mthumb -c -o $@ $<

bootloader.o: bootloader.S kernel.bin
	$(CC) -x assembler-with-cpp $(CFLAGS) -mcpu=$(CPU_CC) -mthumb -c -o $@ bootloader.S

kernel.bin: kernel.S print.S lscript_kernel.ld
	$(CC) -x assembler-with-cpp $(CFLAGS) -mcpu=$(CPU_CC) -mthumb -c kernel.S -o kernel.o
	$(CC) -x assembler-with-cpp $(CFLAGS) -mcpu=$(CPU_CC) -mthumb -c print.S -o print_kernel.o
	$(CC) -mcpu=$(CPU_CC) -mthumb $(LDFLAGS) -T./lscript_kernel.ld -o kernel.elf kernel.o print_kernel.o
	$(OBJCOPY) -O binary kernel.elf kernel.bin

$(TARGET).elf: $(SOBJS) lscript.ld
	$(CC) -mcpu=$(CPU_CC) -mthumb $(LDFLAGS) -T./lscript.ld -o $@ $(SOBJS)

$(TARGET).bin: $(TARGET).elf
	$(OBJCOPY) -O binary $(TARGET).elf $(TARGET).bin

qemu_run: target
	SDL_VIDEODRIVER=x11 SDL_RENDER_DRIVER=software 	$(QEMU) --verbose --verbose --board $(BOARD) --mcu $(MCU) -d unimp,guest_errors 	--image $(TARGET).elf --semihosting-config enable=on,target=native

qemu: target
	SDL_VIDEODRIVER=x11 SDL_RENDER_DRIVER=software 	$(QEMU) --verbose --verbose --board $(BOARD) --mcu $(MCU) -d unimp,guest_errors 	--image $(TARGET).elf --semihosting-config enable=on,target=native 	-gdb tcp::$(TCP_ADDR) -S

clean:
	rm -f *.o *.elf *.bin
