#!/bin/bash
# Copies the repo to the Mac (ssh alias macmini) as ~/Github/GMStableDiffusion. Build trees and third_party sources on the Mac are kept.
#     bash tools/mac/sync_to_mac.sh
set -eu
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"
tar cf - --exclude=.git --exclude='*/source/out' --exclude='./build' --exclude='*/third_party/sdcpp' --exclude='*/third_party/ggml' --exclude='*/third_party/*-headers' --exclude='*.dylib' --exclude='*.dll' --exclude='*.so' --exclude='*.zip' . | ssh -o BatchMode=yes macmini 'mkdir -p ~/Github/GMStableDiffusion && cd ~/Github/GMStableDiffusion && tar xf - && echo synced to mac' 2>&1 | grep -v -i -E 'post-quantum|store now|upgraded'
