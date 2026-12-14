#!/bin/bash
# Copies the repo to the Windows PC (ssh alias windowspc) as C:\Github\GMStableDiffusion, without .git, build trees,
# binaries and downloads.
#     bash tools/windows/sync_to_pc.sh
set -eu
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"; mkdir -p build
tar czf build/to_pc.tgz --exclude=.git --exclude=./build --exclude='*/source/out' --exclude='*/third_party/sdcpp' --exclude='*/third_party/ggml' \
  --exclude='*/third_party/*-headers' --exclude='*.dylib' --exclude='*.so' --exclude='*.dll' --exclude='*.zip' .
quiet() { grep -v -i -E 'post-quantum|store now|upgraded' || true; }
ssh -n -o BatchMode=yes windowspc '(if not exist C:\gmx\gmsd mkdir C:\gmx\gmsd) & (if not exist C:\Github\GMStableDiffusion mkdir C:\Github\GMStableDiffusion)' 2>&1 | quiet
scp -q -o BatchMode=yes build/to_pc.tgz windowspc:C:/gmx/gmsd/to_pc.tgz 2>&1 | quiet
ssh -n -o BatchMode=yes windowspc 'cd /d C:\Github\GMStableDiffusion && tar xzf C:\gmx\gmsd\to_pc.tgz && echo synced to windows' 2>&1 | quiet
