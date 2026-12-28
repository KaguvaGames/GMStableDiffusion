# Testing

The demo project runs its tests by itself when it is built with the Igor config `Autotest`. It writes `gmsd_autotest_log.txt` and
some pictures (`gmsd_autotest_*.png`) to the save folder, then makes two items and a sketchbook painting in the demo, takes screenshots and
ends. Last full runs with both models, 2026-12-28: 96/0 on the Mac mini M1 and on Windows with a GTX 1050.

`bash tools/mac/sd_show_mac.sh` films the sketchbook after `sd_run_mac.sh` has built it.

```
bash tools/mac/sd_run_mac.sh                                              # Mac: builds the library, then the game, runs it
powershell -ExecutionPolicy Bypass -File tools\windows\sd_task.ps1       # Windows, also over SSH: in the desktop session
bash tools/linux/build.sh [cpu | vulkan]                                  # Linux: the library; then build the game with Igor or the IDE
bash tools/mac/ios_sim.sh                                                 # iOS simulator, on a Mac: library, Xcode project, app, run
bash tools/android_build.sh                                               # Android: the library (needs an NDK)
powershell -ExecutionPolicy Bypass -File tools\windows\sd_apk.ps1 -Autotest     # Android: the app
bash tools/mac/run_android.sh <apk> 1500 <folder>/sdxs-512-q8.gguf        # Android: run it on an emulator, on a Mac
powershell -ExecutionPolicy Bypass -File tools\windows\sd_apk.ps1 -Autotest -Model <folder>\sdxs-512-q8.gguf   # a phone: the model inside the app
```

The iOS simulator uses the processor: its pretended graphics chip crashes inside Apple's own Metal code. Real iPhones use Metal.

**Models:** set the environment variable `GMSD_MODELS` to a folder with the files of [MODELS.md](MODELS.md) under the names given
there. Without `sdxs-512-q8.gguf` only the parts that need no model run. `sd15-q8.gguf`, `lcm-lora-sd15.safetensors` and
`taesd.safetensors` are only used when there is a graphics device.

| Test | What it checks |
|---|---|
| basics, devices | version, memory numbers, the list of devices |
| wrong arguments, wrong image options | every bad value gives the right `SDError` and no job starts |
| images | create, read (offset, red and blue exchanged), CRC-32, resize, background removal, PNG read back by GameMaker, surface and sprite round trips to the byte |
| a file that is no model, a device that is not there | a clear error, once, and nothing left behind |
| load | returns at once, one callback, the game's frames meanwhile |
| text to image, fixed seed | a real picture (contrast, smoothness, "a red apple" is red), the same checksum twice, another one for another seed, the game's frames meanwhile, progress that only goes up |
| several images, waiting jobs | `count`, seed + 1, queued jobs, a random seed that is reported |
| cancel | a waiting and a running job; the next picture is the same as before |
| preview, image to image, inpainting | pictures of the unfinished image; a low strength stays close; only the white part of the mask changes |
| not enough memory | 4096 x 4096 is refused before anything breaks |
| weights out and in again, free while working | memory comes back, two cancelled jobs get one callback each |
| SD 1.5 with a LoRA | the larger model, the tiny decoder, full size previews, the LoRA changes the picture, a picture from a drawing |
| shutdown | everything is free, and it can be used again |

`gmsd_bench` (CMake option `-DGMSD_BENCH=ON`, `tools/bench/bench.cpp`) runs the engine without GameMaker, for timings and memory.

Found on the way, not the extension's doing: in GameMaker 2024.14.4.268's iOS simulator a `draw_rectangle` that comes right after a
`draw_circle` is not drawn. A mask made that way is black and inpainting then changes nothing. Draw the rectangle first, or use a sprite.
