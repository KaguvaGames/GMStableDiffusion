#!/bin/bash
# Builds AndroidSource/libs/arm64-v8a/libGMStableDiffusion.so (processor only) from Windows (Git Bash) or Linux.
#     ANDROID_NDK_HOME=<ndk r27 or later> bash tools/android_build.sh [build folder, short on Windows]
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; S="$ROOT/source/GMStableDiffusion_gml/extensions/GMStableDiffusion/source"
B="${1:-$S/out/build/android-arm64-v8a-release}"; LOG="$ROOT/build/android.log"; mkdir -p "$ROOT/build"
bash "$ROOT/tools/fetch_sdcpp.sh" > /dev/null || exit 1
cd "$S" && cmake --preset android-arm64-v8a-release -B "$B" > "$LOG" 2>&1 && cmake --build "$B" -j "${JOBS:-2}" >> "$LOG" 2>&1 \
    || { echo "BUILD FAILED"; grep -E "error|FAILED" -A4 "$LOG" | head -40; exit 1; }
grep -E "native/.*(warning|error)" "$LOG"; find "$S/../AndroidSource" -name "*.so" -exec ls -la {} +
