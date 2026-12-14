#!/bin/bash
# Runs extgen on the Mac and copies everything it generated back into this repo (run from the repo's machine).
#     bash tools/mac/extgen.sh
set -eu
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"; cd "$ROOT"
bash tools/mac/sync_to_mac.sh
G=source/GMStableDiffusion_gml; E=$G/extensions/GMStableDiffusion
ssh -o BatchMode=yes macmini "cd ~/Github/GMStableDiffusion/$E/source && ~/tools/extgen/extgen --config config.json | grep -v -- '->'" 2>/dev/null
ssh -o BatchMode=yes macmini "cd ~/Github/GMStableDiffusion && tar cf - docs/extgen_docs.js $G/scripts/GMStableDiffusion_API $G/scripts/ExtensionCore_api $E/GMStableDiffusion.yy $E/injections \
  $E/AndroidSource/Java/code_gen $E/source/code_gen $E/source/cmake $E/source/CMakeLists.txt $E/source/CMakePresets.json $E/source/extgen.schema.json $E/source/config.json \
  \$(ls -d $E/source/templates 2>/dev/null)" 2>/dev/null | tar xf -
python tools/patch_after_extgen.py
echo "generated files are in the repo"
