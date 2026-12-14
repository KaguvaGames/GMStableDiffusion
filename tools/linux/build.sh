#!/bin/bash
# Builds libGMStableDiffusion.so on Linux (clang 14 or gcc 11 and later, CMake, Ninja, git, python3).
#     bash tools/linux/build.sh [cpu | vulkan]      vulkan (default) also builds glslc, the shader compiler (slow, once)
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"; cd "$ROOT"
WHAT="${1:-vulkan}"; J="${JOBS:-4}"; CM="${CMAKE:-cmake}"
S=source/GMStableDiffusion_gml/extensions/GMStableDiffusion/source; B="$S/out/build/linux-$WHAT"; LOG="$ROOT/build/linux_$WHAT.log"
mkdir -p build; bash tools/fetch_sdcpp.sh > /dev/null || exit 1
A=(-DGMSD_VULKAN=OFF)
if [ "$WHAT" = vulkan ]; then
    G="$ROOT/build/glslc/shaderc/glslc/glslc"
    if [ ! -x "$G" ]; then
        $CM -S tools/glslc -B build/glslc -G Ninja -DCMAKE_BUILD_TYPE=Release > build/glslc.log 2>&1 && nice $CM --build build/glslc --target glslc_exe -j "$J" >> build/glslc.log 2>&1
        [ -x "$G" ] || { echo "GLSLC BUILD FAILED"; tail -5 build/glslc.log; exit 1; }
    fi
    export GLSLC="$G"; A=(-DGMSD_VULKAN=ON "-DVulkan_GLSLC_EXECUTABLE=$G")
fi
# the compiler wants up to 2.6 GB for vocab.cpp (the word lists) and for each file of shaders: one at a time first
BIG=third_party/sdcpp/CMakeFiles/stable-diffusion.dir/src/tokenizers/vocab/vocab.cpp.o; [ "$WHAT" = vulkan ] && BIG="$BIG ggml-vulkan"
$CM -S $S -B $B -G Ninja -DCMAKE_BUILD_TYPE=Release -DGMSD_BENCH=ON "${A[@]}" > "$LOG" 2>&1 \
    && nice $CM --build $B -j 1 --target $BIG >> "$LOG" 2>&1 \
    && nice $CM --build $B -j "$J" >> "$LOG" 2>&1 \
    || { echo "BUILD FAILED"; grep -E "error" -A5 "$LOG" | head -40; tail -3 "$LOG"; exit 1; }
grep -E "native/.*(warning|error)" "$LOG"
strip --strip-unneeded $S/../libGMStableDiffusion.so; ls -la $S/../libGMStableDiffusion.so
