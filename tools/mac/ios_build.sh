#!/bin/bash
# Builds iOSSourceFromMac/GMStableDiffusion.zip (xcframework: device arm64, simulator arm64 + x86_64) on a Mac:
#     bash tools/mac/ios_build.sh
# extgen's packaging only takes the extension's own code, so the library's static parts are added to each slice here.
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"; N=GMStableDiffusion; EXT="$ROOT/source/${N}_gml/extensions/$N"; LOG="$ROOT/build/ios.log"
export PATH="$HOME/tools/bin:$PATH"; mkdir -p "$ROOT/build"
HEAVY=""; [ -x "$HOME/tools/heavy.sh" ] && HEAVY="$HOME/tools/heavy.sh"
bash "$ROOT/tools/fetch_sdcpp.sh" > /dev/null || exit 1
cd "$EXT/source" || exit 1
cmake --preset ios-xcframework-native-release > "$LOG" 2>&1 \
    && $HEAVY cmake --build out/build/ios-xcframework-native-release --config Release --target package_ios_xcframework >> "$LOG" 2>&1 \
    || { echo "XCFRAMEWORK FAILED"; grep -E "error" -A3 "$LOG" | head -40; tail -5 "$LOG"; exit 1; }
X="out/ios_xcframework/$N.xcframework"
merge() {   # <build folder> <configuration> <slice>
    local libs; libs=$(find "out/_xcbuild_ios/$1" -name "*.a" -path "*/$2/*" -not -path "*/build/*" | sort)      # onig, zip and utf8proc are inside libstable-diffusion.a
    [ "$(echo "$libs" | wc -l)" -eq 6 ] || { echo "parts are missing in $1:"; echo "$libs"; exit 1; }
    xcrun libtool -static -no_warning_for_no_symbols -o "$X/$3/merged.a" $libs 2>&1 | grep -v "duplicate member name"
    mv "$X/$3/merged.a" "$X/$3/lib$N.a"; xcrun strip -S "$X/$3/lib$N.a" 2>/dev/null; ls -la "$X/$3/lib$N.a"
    otool -arch arm64 -l "$X/$3/lib$N.a" | grep minos | sort | uniq -c
}
merge device Release-iphoneos ios-arm64
merge sim Release-iphonesimulator ios-arm64_x86_64-simulator
mkdir -p "$EXT/iOSSourceFromMac"; rm -f "$EXT/iOSSourceFromMac/$N.zip"
(cd out/ios_xcframework && zip -q -r -y "$EXT/iOSSourceFromMac/$N.zip" "$N.xcframework"); ls -la "$EXT/iOSSourceFromMac"
