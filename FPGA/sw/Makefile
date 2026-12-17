#-----------------------------------------------------------------------------
# Firmware build for the single-cycle RV32I Hello World SoC
#
#   make          -> build/hello.elf, build/hello.bin, ../rtl/soc/rom_init.hex
#   make hex      -> only regenerate the ROM image
#   make dump     -> disassemble build/hello.elf
#   make clean
#-----------------------------------------------------------------------------
CROSS   ?= /home/houdonghui/risc_v_tool_chain/bin/riscv64-unknown-elf-
CC      := $(CROSS)gcc
OBJCOPY := $(CROSS)objcopy
OBJDUMP := $(CROSS)objdump
SIZE    := $(CROSS)size

ARCH    := -march=rv32i -mabi=ilp32
CFLAGS  := $(ARCH) -nostdlib -nostartfiles -ffreestanding -Os -Wall
LDFLAGS := $(ARCH) -T linker.ld -nostdlib -nostartfiles

SRC     := src/hello.S
BUILD   := build
ELF     := $(BUILD)/hello.elf
BIN     := $(BUILD)/hello.bin
ROMHEX  := ../rtl/soc/rom_init.hex

.PHONY: all hex dump clean
all: $(ROMHEX)

$(BUILD):
	mkdir -p $(BUILD)

$(ELF): $(SRC) linker.ld | $(BUILD)
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $(SRC)
	$(SIZE) $@

$(BIN): $(ELF)
	$(OBJCOPY) -O binary $< $@

# 32-bit little-endian words, one per line: the format $readmemh expects.
$(ROMHEX): $(BIN)
	python3 ../scripts/bin2hex.py $(BIN) $@

hex: $(ROMHEX)

dump: $(ELF)
	$(OBJDUMP) -d $<

clean:
	rm -rf $(BUILD) $(ROMHEX)
