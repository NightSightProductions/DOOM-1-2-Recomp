# DOOM 1 + 2 on Recomp-Framework (framework/, target win64): a 64-bit Windows game recompiled to native arm64 macOS.
#   make gen           translate orig.exe -> gen/*.c
#   make -j8 build     build build/boot
#   make package       build/DOOM12.app
#   make runtime       compile the framework's runtime and src/ without the game (a quick check)
FW        = framework
BUILD     = build
GAME_EXE  = orig.exe
APP_NAME  = DOOM12
APP_DISPLAY = DOOM 1 + 2
BUNDLE_ID = com.example.doom-1-2-recomp
GAME_SRC  = src/game.c src/v8_flags.c
NATIVE    = native.txt
PATCHES   = patches.txt
-include modules.mk
# V8 runs without its JIT (src/v8_flags.c); modules.mk is rewritten by `recomp modules`, so this is added here
v8_OPTS += --native native_v8.txt
# V8's builtins are machine code V8 generated, not compiled C++: v8_builtins.txt (from the framework's
# win64/tools/v8_builtins.py) says where each is, and they pass values in registers the Windows convention says a
# call keeps
v8_OPTS += --v8-builtins v8_builtins.txt --no-abi-trim
# The game's Direct3D 11 renderer runs on DXMT (Metal), and its Vulkan renderer on the KosmicKrisp the app bundles
# (`make kosmickrisp` stages it in build/kosmickrisp).
D3D11_BACKEND = dxmt
# MSVC's cold blocks set the flags and jump back into hot code that reads them; the translation carries the flags
# across that jump
RECOMP_CARRY_FLAGS = 1
include $(FW)/win64/win64.mk

build: $(BUILD)/boot
package: app
.PHONY: build package
