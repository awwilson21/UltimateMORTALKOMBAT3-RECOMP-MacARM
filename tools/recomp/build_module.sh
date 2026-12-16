#!/usr/bin/env bash
# build_module.sh <generated dir> <game> <sdk dir> <output .so|.dll> [C++ compiler command]
# Compiles the C++ written by mkrecomp into a loadable module. The SDK dir holds rc_abi.h,
# rc_module.h and 34010macros.h; any C++ compiler works (g++, clang++, "zig c++").
set -e
GEN=$1; GAME=$2; SDK=$(cd "$3" && pwd); CXX=${5:-g++}
mkdir -p "$(dirname "$4")"; OUT=$(cd "$(dirname "$4")" && pwd)/$(basename "$4")
FLAGS="-std=c++17 -O2 -fvisibility=hidden -fno-strict-aliasing -w -I$SDK"
case "$OUT" in
  *.dll) LINK="-shared"; case "$CXX" in *zig*) FLAGS="$FLAGS -target x86_64-windows-gnu";; *) LINK="$LINK -static-libgcc -static-libstdc++";; esac ;;
  *) FLAGS="$FLAGS -fPIC"; if [ "$(uname -s)" = Darwin ]; then LINK="-bundle"; else LINK="-shared"; fi ;;
esac
cd "$GEN"
JOBS=$(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 4)
export FLAGS CXX
xargs -P "$JOBS" -I{} sh -c '$CXX $FLAGS -c "{}" -o "{}.o" || exit 255' < "rc_$GAME.files"
$CXX $FLAGS $LINK -o "$OUT" $(sed 's/$/.o/' "rc_$GAME.files")
echo "$OUT"
