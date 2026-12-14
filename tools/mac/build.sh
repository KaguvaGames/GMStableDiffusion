#!/bin/bash
# Builds the universal libGMStableDiffusion.dylib: Metal for Apple silicon, the processor only for Intel Macs.
# ggml cannot be built for both at once, so this makes two builds and joins them. Needs cmake, Ninja or make, and Xcode's
# command line tools.
#     bash tools/mac/build.sh [arm64 | x86_64 | both]
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
export PATH="$HOME/tools/bin:$PATH"
HEAVY=""; [ -x "$HOME/tools/heavy.sh" ] && HEAVY="$HOME/tools/heavy.sh"     # this shared Mac: two big builds at once at most
E="$ROOT/source/GMStableDiffusion_gml/extensions/GMStableDiffusion"
WHAT="${1:-both}"; LOG="$E/source/out/mac_build.log"
bash "$ROOT/tools/fetch_sdcpp.sh" > /dev/null || exit 1
mkdir -p "$E/source/out"; : > "$LOG"
for A in arm64 x86_64; do
    [ "$WHAT" = both ] || [ "$WHAT" = $A ] || continue
    B="$E/source/out/build/macos-$A"
    cmake -S "$E/source" -B "$B" -DCMAKE_BUILD_TYPE=Release -DCMAKE_OSX_ARCHITECTURES=$A -DCMAKE_OSX_DEPLOYMENT_TARGET=13.0 -DGMSD_BENCH=ON >> "$LOG" 2>&1 \
        && nice $HEAVY cmake --build "$B" -j "${JOBS:-6}" >> "$LOG" 2>&1 || { echo "BUILD FAILED ($A)"; grep -E "error" -A5 "$LOG" | head -40; exit 1; }
    grep -E "native/.*(warning|error)" "$LOG"
    strip -x -o "$B/stripped.dylib" "$B/libGMStableDiffusion.dylib" 2>> "$LOG" || exit 1
done
PARTS=$(ls "$E"/source/out/build/macos-{arm64,x86_64}/stripped.dylib 2>/dev/null)
lipo -create $PARTS -output "$E/libGMStableDiffusion.dylib" && codesign -s - -f "$E/libGMStableDiffusion.dylib" 2>> "$LOG"
# without a target the compiler asks for the macOS it runs on, which no Intel Mac can have
for A in $(lipo -archs "$E/libGMStableDiffusion.dylib"); do echo "$A: macOS $(otool -arch $A -l "$E/libGMStableDiffusion.dylib" | awk '/minos/{print $2}') and later"; done
lipo -info "$E/libGMStableDiffusion.dylib"; ls -la "$E/libGMStableDiffusion.dylib"
