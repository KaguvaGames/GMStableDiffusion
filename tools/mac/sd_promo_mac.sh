#!/bin/bash
# Films the promo pages on the Mac, after sd_run_mac.sh has built the demo (BUILD_ONLY=1):
#     bash tools/mac/sd_promo_mac.sh film dice+cards+queue      the pages (obj_sd_promo)
#     bash tools/mac/sd_promo_mac.sh pick 6                     only the paintings, 6 seeds each
#     bash tools/mac/sd_promo_mac.sh book                       the sketchbook, clean (no words)
# The PNGs land in the runner's save folder, gmsd_promo/; they are moved to $OUT (default ~/gmsd_promo_out) and each page becomes an MP4
# (1920 x 1080, 60 a second, H.264 crf 16; GMSD_EVERY=N saves only every Nth picture, for a quick look) with FFMPEG (default ~/gb/ffmpeg). GMSD_MODELS = the folder of the model files.
set -u
D=/tmp/gmx_gmsd/bin/game.ios; RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
SAVE="$HOME/Library/Application Support/com.yoyogames.macyoyorunner"; S="$SAVE/gmsd_promo"; OUT="${OUT:-$HOME/gmsd_promo_out}"; FF="${FFMPEG:-$HOME/gb/ffmpeg}"
L=/tmp/gmx_gmsd/promo.log
[ -e "$S" ] && { echo "$S is still there: move it away first"; exit 1; }
mkdir -p "$S" "$OUT"; rm -f "$L"
case "$1" in
    film) ENV=(--env "GMSD_FILM=$2") ;;
    pick) ENV=(--env "GMSD_PICK=$2") ;;
    book) ENV=(--env "GMSD_SHOW=clean") ;;
esac
open -n -a "$RT/mac/YoYo Runner.app" "${ENV[@]}" --env "GMSD_EVERY=${GMSD_EVERY:-1}" --env "GMSD_MODELS=${GMSD_MODELS:-$HOME/gmsd_models}" --stdout "$L" --stderr "$L" --args -game "$D"
sleep 5; for i in $(seq 3600); do pgrep -f "game $D" >/dev/null || break; grep -q "ERROR in action" "$L" && break; sleep 1; done
grep -A9 "ERROR in action" "$L" | head -12; pkill -f "game $D"
grep -A3 "Error compiling shader" "$L" | head -8
grep "promo:\|film:" "$L" | tail -40
STAMP=$(date +%Y%m%d-%H%M%S); mkdir -p "$OUT/$STAMP"; mv "$S"/* "$OUT/$STAMP"/ 2>/dev/null; rmdir "$S"
cd "$OUT/$STAMP"
[ -x "$FF" ] || { echo "no ffmpeg at $FF: the PNGs are not made into MP4s"; echo "out: $OUT/$STAMP"; exit 0; }
for n in $(ls *_0000.png 2>/dev/null | sed 's/_0000.png//'); do
    "$FF" -v error -y -framerate 60 -i "${n}_%04d.png" -c:v libx264 -crf 16 -preset slow -pix_fmt yuv420p -movflags +faststart "$n.mp4" && \
    "$FF" -v error -i "$n.mp4" -f null - && echo "$n.mp4 $(ls ${n}_*.png | wc -l) pictures, $(md5 -q $n.mp4)"
done
echo "out: $OUT/$STAMP"
