#!/bin/bash
# Renders the demo's film on the Mac, after sd_run_mac.sh has built it: pictures in the runner's save folder, show/0000.png...
#     bash tools/mac/sd_show_mac.sh [1 | pick]      pick: only the paintings, with GMSD_SEEDS seeds each, to choose from
D=/tmp/gmx_gmsd/bin/game.ios; RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
S="$HOME/Library/Application Support/com.yoyogames.macyoyorunner/show"; rm -rf "$S"
open -n -a "$RT/mac/YoYo Runner.app" --env "GMSD_SHOW=${1:-1}" --env "GMSD_SEEDS=${GMSD_SEEDS:-1}" \
    --env "GMSD_MODELS=${GMSD_MODELS:-$HOME/gmsd_models}" --stdout /tmp/gmx_gmsd/show.log --stderr /tmp/gmx_gmsd/show.log --args -game "$D"
sleep 5; for i in $(seq 1800); do pgrep -f "game $D" >/dev/null || break; sleep 1; done
pkill -f "game $D"; grep "film:" /tmp/gmx_gmsd/show.log; echo "film done"
