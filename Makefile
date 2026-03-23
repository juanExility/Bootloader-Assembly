ASM     = nasm
IMG     = bootloader.img
STAGE1  = boot.bin
STAGE2  = stage2.bin

all: $(IMG)

$(STAGE1): boot.asm
	$(ASM) -f bin -o $@ $<

$(STAGE2): stage2.asm
	$(ASM) -f bin -o $@ $<

$(IMG): $(STAGE1) $(STAGE2)
	dd if=/dev/zero    of=$(IMG) bs=512 count=2880
	dd if=$(STAGE1)    of=$(IMG) bs=512 seek=0 conv=notrunc
	dd if=$(STAGE2)    of=$(IMG) bs=512 seek=1 conv=notrunc

run: $(IMG)
	qemu-system-x86_64 -drive format=raw,file=$(IMG) -m 32M

clean:
	rm -f $(STAGE1) $(STAGE2) $(IMG)

.PHONY: all run clean
