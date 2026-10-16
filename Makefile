SRC_DIR   := src
BUILD_DIR := build
TARGET    := $(BUILD_DIR)/roguelike

ASM       := nasm
LD        := ld
ASFLAGS   := -f elf64 -g -F dwarf -w+all -w-reloc-rel-dword -I $(SRC_DIR)/
LDFLAGS   := -pie -dynamic-linker /lib64/ld-linux-x86-64.so.2 -z noexecstack -z relro -z now
LDLIBS    := -lSDL3 -lSDL3_image

SRCS := $(wildcard $(SRC_DIR)/*.asm)
OBJS := $(patsubst $(SRC_DIR)/%.asm,$(BUILD_DIR)/%.o,$(SRCS))
DEPS := $(OBJS:.o=.d)

.PHONY: all run clean

all: $(TARGET)

$(TARGET): $(OBJS)
	$(LD) $(LDFLAGS) -o $@ $^ $(LDLIBS)

$(BUILD_DIR)/%.o: $(SRC_DIR)/%.asm | $(BUILD_DIR)
	$(ASM) $(ASFLAGS) -MD $(@:.o=.d) -MP -o $@ $<

$(BUILD_DIR):
	mkdir -p $@

run: $(TARGET)
	./$(TARGET)

clean:
	rm -rf $(BUILD_DIR)

-include $(DEPS)
