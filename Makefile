# Префікс тулчейну для крос-компіляції під ARM
SDK_PREFIX ?= arm-none-eabi-

# Інструменти збірки
CC      = $(SDK_PREFIX)gcc
LD      = $(SDK_PREFIX)ld
OBJCOPY = $(SDK_PREFIX)objcopy

# Емулятор та параметри плати
QEMU     = qemu-system-gnuarmeclipse
BOARD   ?= STM32F4-Discovery
MCU      = STM32F407VG

# Назва вихідного файлу та параметри процесора
TARGET   = firmware
CPU_CC   = cortex-m4
TCP_ADDR = 1234

# Ціль за замовчуванням
all: target

# Збірка: компіляція → компонування → конвертація в бінарний образ
target:
	$(CC) -x assembler-with-cpp -c -O0 -g3 -mcpu=$(CPU_CC) -mthumb -Wall start.S -o start.o
	$(CC) start.o -mcpu=$(CPU_CC) -mthumb -Wall --specs=nosys.specs -nostdlib -lgcc -T./lscript.ld -o $(TARGET).elf
	$(OBJCOPY) -O binary -F elf32-littlearm $(TARGET).elf $(TARGET).bin

# Запуск QEMU — очікує підключення GDB через порт 1234
qemu:
	$(QEMU) --verbose --verbose --board $(BOARD) --mcu $(MCU) \
		-d unimp,guest_errors --image $(TARGET).bin \
		--semihosting-config enable=on,target=native -gdb tcp::$(TCP_ADDR) -S

# Очищення артефактів збірки
clean:
	-rm *.o *.elf *.bin
