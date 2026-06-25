SRC:=./src
BUILD:=./build
INCLUDE:=./$(SRC)/include

$(BUILD)/%.bin : $(SRC)/%.asm
	$(shell mkdir -p $(dir $@))
	nasm -fbin $< -o $@

$(BUILD)/master.img : \
	$(BUILD)/boot/boot.bin \
	$(BUILD)/boot/loader.bin
	yes | bximage -func=create -hd=16 -imgmode=flat -q -sectsize=512 $@
	dd if=$(BUILD)/boot/boot.bin of=$@ bs=512 conv=notrunc count=1 seek=0
	dd if=$(BUILD)/boot/loader.bin of=$@ bs=512 conv=notrunc count=4 seek=2

qemu : $(BUILD)/master.img
	qemu-system-i386 \
	-m 32M \
	-hda $< \
	-boot c

.PHONY : clean
clean:
	rm -rf $(BUILD)