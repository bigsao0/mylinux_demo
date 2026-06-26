SRC:=./src
BUILD:=./build
INCLUDE:=./$(SRC)/include

CC:=gcc
CFLAGS:=-m32
CFLAGS+=-c
CFLAGS+=-g
CFLAGS+=-nostdinc
CFLAGS+=-nostdlib
CFLAGS+=-fno-builtin
CFLAGS+=-fno-pic
CFLAGS+=-fno-pie
CFLAGS+=-fno-stack-protector
CFLAGS+=-I$(INCLUDE)

LD:=ld
LDFLAGS:=-melf_i386
LDFLAGS+=-static
LDFLAGS+=-Ttext 0x10000

$(BUILD)/%.bin : $(SRC)/%.asm
	$(shell mkdir -p $(dir $@))
	nasm -fbin $< -o $@

$(BUILD)/%.o : $(SRC)/%.asm
	$(shell mkdir -p $(dir $@))
	nasm -felf32 $< -o $@

$(BUILD)/%.o : $(SRC)/%.c
	$(shell mkdir -p $(dir $@))
	$(CC) $(CFLAGS) $< -o $@

$(BUILD)/kernel.elf : \
	$(BUILD)/kernel/start.o \
	$(BUILD)/kernel/main.o \
	$(BUILD)/lib/string.o
	$(shell mkdir -p $(dir $@))
	$(LD) $(LDFLAGS) $^ -o $@

$(BUILD)/system.bin : $(BUILD)/kernel.elf
	$(shell mkdir -p $(dir $@))
	objcopy -Obinary $< $@

$(BUILD)/master.img : \
	$(BUILD)/boot/boot.bin \
	$(BUILD)/boot/loader.bin \
	$(BUILD)/system.bin
	yes | bximage -func=create -hd=16 -imgmode=flat -q -sectsize=512 $@
	dd if=$(BUILD)/boot/boot.bin of=$@ bs=512 conv=notrunc count=1 seek=0
	dd if=$(BUILD)/boot/loader.bin of=$@ bs=512 conv=notrunc count=4 seek=2
	dd if=$(BUILD)/system.bin of=$@ bs=512 conv=notrunc count=200 seek=10

qemu : $(BUILD)/master.img
	qemu-system-i386 \
	-m 32M \
	-hda $< \
	-boot c

gqemu : $(BUILD)/master.img
	qemu-system-i386 \
	-m 32M \
	-hda $< \
	-boot c \
	-s -S

bochs : $(BUILD)/master.img
	bochs -q

.PHONY : clean
clean:
	rm -rf $(BUILD)