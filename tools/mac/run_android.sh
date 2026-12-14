#!/bin/bash
# Runs the autotest APK (tools/windows/sd_apk.ps1 -Autotest) on the Mac's Android emulator, up to its RESULT line.
#     bash tools/mac/run_android.sh <apk> [seconds] [model file]      the model: sdxs-512-q8.gguf, else only the tests without one
# Takes the same lock as ~/tools/emu_run.sh: one app at a time.
export JAVA_HOME=~/tools/jdk17/Contents/Home ANDROID_HOME=~/Library/Android/sdk
A="$ANDROID_HOME/platform-tools/adb -s emulator-5554"; P=com.kaguva.gmstablediffusion; O=~/emu/$P; L=~/emu/.lock
for i in $(seq 1 360); do
  mkdir $L 2>/dev/null && { echo $$ > $L/pid; break; }
  P0=$(cat $L/pid 2>/dev/null); [ -n "$P0" ] && ! kill -0 "$P0" 2>/dev/null && rm -rf $L
  sleep 5
done
[ "$(cat $L/pid 2>/dev/null)" = $$ ] || { echo "emulator busy"; exit 9; }
trap 'rm -rf $L' EXIT
bash ~/tools/emu_start.sh </dev/null >/dev/null 2>&1
rm -rf "$O"; mkdir -p "$O"
$A uninstall $P >/dev/null 2>&1; $A install -r -g "$1" 2>&1 | tail -1
if [ -n "${3:-}" ]; then D=/sdcard/Android/data/$P/files/models; $A shell mkdir -p $D; $A push "$3" $D/ 2>&1 | tail -1; 
  # adb made the folder, so the app may not look into it: give it to the app (an emulator image without Google Play lets us)
  U=$($A shell su 0 stat -c %u /data/data/$P | tr -d '\r'); $A shell su 0 chown -R $U:ext_data_rw /data/media/0/Android/data/$P
  $A shell su 0 ls -la /data/media/0/Android/data/$P/files/models
fi
$A shell 'cat /proc/meminfo | head -3'
$A logcat -c; $A logcat -G 8M
$A shell monkey -p $P -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
E=$(($(date +%s) + ${2:-600})); END="time limit"
while [ "$(date +%s)" -lt $E ]; do
  sleep 5
  $A logcat -d > "$O/log.txt" 2>/dev/null
  grep -q "GMStableDiffusion: RESULT" "$O/log.txt" && { END=result; $A exec-out screencap -p > "$O/shot.png"; break; }
  # adb itself loses the connection on a busy Mac: only an answer without the app counts, three times in a row
  R=$($A shell "pidof $P; echo answered" 2>/dev/null | tr -d '\r'); case "$R" in answered) GONE=$((${GONE:-0} + 1));; *) GONE=0;; esac
  [ ${GONE:-0} -ge 3 ] && { END="app gone"; break; }
done
$A wait-for-device; $A logcat -d > "$O/log.txt"
echo "end: $END"
grep -E 'FATAL|signal [0-9]+ \(SIG|UnsatisfiedLink|dlopen failed|lowmemorykiller.*gmstable' "$O/log.txt" | head -8
grep "GMStableDiffusion: " "$O/log.txt" | sed 's/.*GMStableDiffusion: //'
$A shell am force-stop $P; $A uninstall $P >/dev/null
