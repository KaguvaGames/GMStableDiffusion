#!/bin/bash
# Downloads the pinned stable-diffusion.cpp, its ggml and the Vulkan / SPIR-V headers (all header-only or built from
# source, no SDK installer) into the extension's third_party folder, without the parts this extension does not build.
#     bash tools/fetch_sdcpp.sh            (Git Bash, macOS, Linux; needs curl, tar and perl)
# Nothing it downloads is committed: third_party/CMakeLists.txt says so when something is missing.
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TP="$ROOT/source/GMStableDiffusion_gml/extensions/GMStableDiffusion/source/third_party"
SDCPP=86b6201095ec1a17a94c4656110eaef76446f22f       # master, 2026-12-12
GGML=5db9ef67837ac4595b7d1470ef8070bf6c69b0f3        # the submodule of that commit (leejet/ggml)
VKH=v1.4.321                                         # KhronosGroup/Vulkan-Headers
SPVH=vulkan-sdk-1.4.321.0                            # KhronosGroup/SPIRV-Headers
mkdir -p "$TP"; cd "$TP"
get() {   # owner/repo ref folder
  [ -f "$3/.ref" ] && [ "$(cat "$3/.ref")" = "$2" ] && { echo "$3: already there"; return; }
  echo "$3: $1 $2"
  rm -rf "$3" "$3.tgz"; mkdir -p "$3"
  curl -sSfL --retry 3 -o "$3.tgz" "https://codeload.github.com/$1/tar.gz/$2"
  tar xzf "$3.tgz" -C "$3" --strip-components 1
  rm -f "$3.tgz"
}
get leejet/stable-diffusion.cpp $SDCPP sdcpp
( cd sdcpp; rm -rf assets examples docker dgl-templates .github docs scripts ggml )
get leejet/ggml $GGML ggml
( cd ggml; rm -rf examples tests docs .github ci )
get KhronosGroup/Vulkan-Headers $VKH vulkan-headers
get KhronosGroup/SPIRV-Headers $SPVH spirv-headers
for p in "$ROOT"/tools/patches/*.patch; do
  [ -f "$p" ] || continue
  d=$(basename "$p" .patch); d=${d%%-*}
  # also on a copy from before the patch was written: one that can be taken back is there already
  ( cd "$d"; patch -p1 -s -f -R --dry-run < "$p" > /dev/null 2>&1 ) && continue
  echo "patch $(basename "$p")"; ( cd "$d"; patch -p1 -s -N < "$p" )
done
echo $SDCPP > sdcpp/.ref; echo $GGML > ggml/.ref; echo $VKH > vulkan-headers/.ref; echo $SPVH > spirv-headers/.ref
du -sh sdcpp ggml vulkan-headers spirv-headers
