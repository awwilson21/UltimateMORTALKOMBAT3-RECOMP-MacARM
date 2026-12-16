CXX ?= g++
CXXFLAGS ?= -std=c++20 -O2 -g -Wno-deprecated-declarations
AR ?= ar
INC = -Isrc/emu -Isrc/mame -Isrc/board
CORE_SRC = src/emu/emu.cpp \
  src/mame/cpu/tms34010/tms34010.cpp src/mame/cpu/tms34010/34010dsm.cpp \
  src/mame/cpu/m6809/m6809.cpp src/mame/cpu/m6809/6x09dasm.cpp \
  src/mame/cpu/adsp2100/adsp2100.cpp src/mame/cpu/adsp2100/2100dasm.cpp \
  src/mame/sound/okiadpcm.cpp src/mame/ymfm/ymfm_opm.cpp src/mame/ymfm/ymfm_misc.cpp src/mame/ymfm/ymfm_adpcm.cpp src/mame/ymfm/ymfm_ssg.cpp \
  src/board/midway_video.cpp src/board/williams_adpcm.cpp src/board/tunit.cpp src/board/dcs.cpp src/board/wunit.cpp
BUILD ?= build/linux
CORE_OBJ = $(patsubst %.cpp,$(BUILD)/%.o,$(CORE_SRC))

$(BUILD)/%.o: %.cpp
	@mkdir -p $(dir $@)
	$(CXX) $(CXXFLAGS) $(INC) -MMD -MP -c $< -o $@

$(BUILD)/libcore.a: $(CORE_OBJ)
	$(AR) rcs $@ $^

all: $(BUILD)/cattest

-include $(CORE_OBJ:.o=.d)


# ---------------- application (Windows: MSYS2 MinGW64 or llvm-mingw cross) ----------------
SDL2W ?= /mingw64
WINCC ?= x86_64-w64-mingw32-gcc
WINCXX ?= x86_64-w64-mingw32-g++
APP_SRC = src/app/main.cpp src/app/menu.cpp src/app/ui_draw.cpp src/app/cheats.cpp src/app/games.cpp src/app/romload.cpp src/app/netplay.cpp src/app/gl_present.cpp src/third_party/miniz/miniz.c
WIN_OUT ?= dist/MKRecomp
win:
	@mkdir -p $(WIN_OUT)
	$(WINCC) -O2 -c src/third_party/miniz/miniz.c -o build/win/miniz.o
	$(WINCXX) -std=c++20 -O2 -Isrc/emu -Isrc/mame -Isrc/board -Isrc/app -Isrc/third_party/miniz -Isrc -I$(SDL2W)/include/SDL2 \
	  src/app/main.cpp src/app/menu.cpp src/app/ui_draw.cpp src/app/cheats.cpp src/app/games.cpp src/app/romload.cpp src/app/netplay.cpp src/app/gl_present.cpp build/win/miniz.o build/win/libcore.a \
	  -L$(SDL2W)/lib -lmingw32 -lSDL2main -lSDL2 -mwindows -static -lwinmm -lsetupapi -loleaut32 -lole32 -limm32 -lversion -lgdi32 -luser32 -lshell32 -luuid -ladvapi32 -lcfgmgr32 -lws2_32 -lwinpthread \
	  -o $(WIN_OUT)/MKRecomp.exe

# ---------------- application (Linux, for testing) ----------------
SDL2L ?= /usr
# static SDL2 by default; LINUX_SDL='-lSDL2' links the system library instead
LINUX_SDL ?= -Wl,-Bstatic -lSDL2 -Wl,-Bdynamic
APP_INC = -Isrc/emu -Isrc/mame -Isrc/board -Isrc/app -Isrc/third_party/miniz -Isrc
$(BUILD)/miniz.o: src/third_party/miniz/miniz.c
	$(CC) -O2 -c $< -o $@
linux-app: $(BUILD)/libcore.a $(BUILD)/miniz.o
	$(CXX) $(CXXFLAGS) $(APP_INC) -I$(SDL2L)/include/SDL2 src/app/main.cpp src/app/menu.cpp src/app/ui_draw.cpp src/app/cheats.cpp src/app/games.cpp src/app/romload.cpp src/app/netplay.cpp src/app/gl_present.cpp \
	  $(BUILD)/miniz.o $(BUILD)/libcore.a -L$(SDL2L)/lib $(LINUX_SDL) -static-libstdc++ -static-libgcc -lm -ldl -lpthread -o $(BUILD)/MKRecomp
$(BUILD)/cattest: tools/headless/cattest.cpp src/app/games.cpp src/app/romload.cpp $(BUILD)/libcore.a $(BUILD)/miniz.o
	$(CXX) $(CXXFLAGS) $(APP_INC) -Isrc $< src/app/games.cpp src/app/romload.cpp src/app/cheats.cpp $(BUILD)/miniz.o $(BUILD)/libcore.a -ldl -o $@
.PHONY: win linux-app

# ---------------- macOS (clang + Homebrew SDL2) ----------------
# headless test: make mac-cattest
MAC_BUILD ?= build/mac
mac-cattest:
	$(MAKE) BUILD=$(MAC_BUILD) $(MAC_BUILD)/cattest
mac-mkrecomp:
	$(MAKE) BUILD=$(MAC_BUILD) $(MAC_BUILD)/mkrecomp

# application: make mac-app  -> dist/MKRecomp/MKRecomp (finds roms/, saves/, recomp/)
# Xcode's external build environment may not include Homebrew in PATH.
BREW ?= $(shell command -v brew 2>/dev/null || { test -x /opt/homebrew/bin/brew && echo /opt/homebrew/bin/brew; } || { test -x /usr/local/bin/brew && echo /usr/local/bin/brew; })
SDL2MAC ?= $(shell if [ -n "$(BREW)" ]; then "$(BREW)" --prefix sdl2 2>/dev/null; fi)
SDL3MAC ?= $(shell if [ -n "$(BREW)" ]; then "$(BREW)" --prefix sdl3 2>/dev/null; fi)
MAC_OUT ?= dist/MKRecomp
mac-app:
	$(MAKE) BUILD=$(MAC_BUILD) SDL2MAC=$(SDL2MAC) MAC_OUT=$(MAC_OUT) $(MAC_OUT)/MKRecomp
$(MAC_OUT)/MKRecomp: $(BUILD)/libcore.a $(BUILD)/miniz.o $(APP_SRC)
	@mkdir -p $(MAC_OUT)
	$(CXX) $(CXXFLAGS) $(APP_INC) -I$(SDL2MAC)/include/SDL2 $(filter %.cpp,$(APP_SRC)) \
	  $(BUILD)/miniz.o $(BUILD)/libcore.a -L$(SDL2MAC)/lib -lSDL2 -Wl,-framework,Cocoa -o $@

# double-clickable bundle: make mac-dist -> $(MAC_OUT)/MKRecomp.app (SDL2 copied inside;
# roms/, recomp/, saves/ and mk_recomp.ini stay beside the bundle)
mac-dist: mac-app
	tools/macos/make_app.sh "$(MAC_OUT)" "$(SDL2MAC)" "$(SDL3MAC)"
.PHONY: mac-cattest mac-mkrecomp mac-app mac-dist

# ---------------- static recompiler (tools/recomp) ----------------
$(BUILD)/mkrecomp: tools/recomp/mkrecomp.cpp src/app/games.cpp src/app/romload.cpp $(BUILD)/libcore.a $(BUILD)/miniz.o
	$(CXX) $(CXXFLAGS) $(APP_INC) -Isrc $< src/app/games.cpp src/app/romload.cpp $(BUILD)/miniz.o $(BUILD)/libcore.a -o $@
