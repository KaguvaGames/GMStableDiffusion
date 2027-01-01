# GMStableDiffusion

Make images inside a GameMaker game with [stable-diffusion.cpp](https://github.com/leejet/stable-diffusion.cpp). Everything runs on
the player's own computer: no server, no account, no Python, no cost per picture.

![A sailing ship, painted by the model from the crayon drawing taped to it](docs/pictures/sketchbook.jpg)

*The demo's sketchbook: the player's crayon drawing (bottom left) and what the model made of it, in 35 s on a Mac mini M1.*

- **Text to image, image to image, inpainting**, seeds, steps, samplers, LoRAs, ControlNet, edges that repeat for textures.
- **The game keeps drawing.** Loading and generating run on a worker thread, with progress, live previews and cancelling.
- **The result is yours at once**: a sprite, a surface, a buffer or a PNG, with the plain background removed if you like.
- **Runs on** graphics cards (Vulkan on Windows and Linux, Metal on Apple silicon) and on the processor alone.
- **Says no in time.** It checks the memory before it loads a model or starts a picture, and every failure has a reason in words.

The game brings the model. **Before you ship one, read [docs/MODELS.md](docs/MODELS.md)**: what each model's licence allows in
a commercial game.

## When to use it

**A good choice for:**

- Games where players describe or sketch something and get a picture of it, with no server and no cost per picture.
- Computers with a graphics card: a GTX 1050 made a 512 x 512 picture in 2 to 4 seconds with a one-step model.

**Better with something else:**

- Pictures that are the same for every player: make them beforehand and ship them as sprites, with no model to download.
- Web games and most phone games: it doesn't run in a browser, and a phone app would carry a model of 650 MB or more.
- Games for children, or prompts shown to other players: there is no content filter, so you would have to add one.

## Quick start

Copy the extension `GMStableDiffusion`, the scripts `GMStableDiffusion_API` and `GMStableDiffusion_Tools`, and the
GM-ExtensionCore resources into your project (or export them as a local package). Put a model in the included files or the
save folder: [sdxs-512-q8.gguf](docs/MODELS.md) (651 MB) is the easiest start. It is for trying things out: SDXS was distilled
from SD Turbo, and its authors held back the next version over "commercial and copyright risks"
([its page](https://huggingface.co/IDKiro/sdxs-512-0.9)). For a game that you sell we recommend SD 1.5 with the LCM LoRA
([docs/MODELS.md](docs/MODELS.md)).

```gml
// Create
sprite = -1;
model = sd_model_load("sdxs-512-q8.gguf", undefined, function(_event)
{
    if (!_event.success) show_debug_message("model: " + _event.message);
});

// Key pressed
var _o = new SDImageOptions();
_o.prompt = "a small red potion, game icon, plain white background";
_o.steps = 1;                                   // what this model wants: see docs/MODELS.md
_o.cfg_scale = 1;
sd_generate(model, _o, function(_result)
{
    if (!_result.success) { show_debug_message(_result.message); return; }
    sprite = sd_image_to_sprite(_result.images[0], true);       // true: no background
    sd_result_free(_result);
});

// Draw
if (sprite != -1) draw_sprite(sprite, 0, x, y);

// Clean Up
sd_model_free(model);
if (sprite != -1) sprite_delete(sprite);
```

Start from the player's drawing:

```gml
var _drawing = sd_image_from_surface(canvas);
_o.init_image = _drawing;
_o.strength = 0.6;                              // 0 keeps the drawing, 1 ignores it
sd_generate(model, _o, on_done, on_progress);
sd_image_free(_drawing);                        // the job has its own copy
```

A better model with a LoRA, previews and a progress bar:

```gml
var _m = new SDModelOptions();
_m.tiny_decoder_path = "taesd.safetensors";
model = sd_model_load("sd15-q8.gguf", _m, on_loaded);

var _lora = new SDLora();
_lora.path = "lcm-lora-sd15.safetensors";
_lora.strength = 1;

_o.loras = [_lora];
_o.steps = 6; _o.cfg_scale = 1.5; _o.sampler = "lcm";
_o.preview = SDPreview.Fast;
sd_generate(model, _o, on_done, function(_p)
{
    bar = _p.progress;                                          // 0 .. 1
    preview_surface = sd_preview_to_surface(_p, preview_surface);
});
```

## How it works

- Functions that create something return a handle above 0 or a negative `SDError`; functions that change something return a
  `SDError` (`Ok` = 0). `sd_last_error()` explains the last failure.
- **Callbacks** run on the game thread at the start of a later frame. The last one of a job or a model comes exactly once, also
  after an error, a cancel or `sd_model_free`.
- **One worker, one job at a time.** More jobs wait in line; a job may be queued while its model still loads.
- **Images** are handles in the computer's memory. Free them with `sd_image_free` or `sd_result_free`. They survive a lost
  surface; sprites and surfaces made from them are normal GameMaker ones, and yours to delete.
- **Relative paths** are looked for in the save folder, then among the included files.
- **The same seed** with the same options, model, device and version gives exactly the same picture. Another graphics card, or the
  processor instead of one, gives a slightly different one: never use it to keep two players in step.
- `sd_model_unload_weights` frees the graphics card for the game and keeps the model ready to come back.

Every function, with its options: [spec.gmidl](source/GMStableDiffusion_gml/extensions/GMStableDiffusion/source/spec.gmidl).

## Speed and memory

One 512 x 512 picture, the model already loaded, seconds:

| Computer | SDXS, 1 step | SD 1.5 + LCM LoRA, 6 steps |
|---|---|---|
| Mac mini, Apple M1, Metal | 0.7 to 1.0 | 10 to 14 |
| GeForce GTX 1050 2 GB (2016), Vulkan | 2.1 to 4.1 | 53 to 67 |
| Intel HD Graphics 630, Vulkan | 30 | not tried |
| Apple M1, processor only, 3 or 4 threads | 35 (256 x 256: 7) | not tried |
| Pixel 9 (Tensor G4), processor only, 7 threads | 256 x 256: 4.9 | not tried |
| Android 15 emulator on the M1, processor only, 3 threads | 256 x 256: 4 | not tried |
| Intel Core i7-7700HQ (2017), processor only, 3 threads | 54 to 129 (256 x 256: 7 to 67) | not tried |

These machines were busy with other work, so the larger numbers are pessimistic; the processor of the i7 was at 100% before the test
began. They are still the point: **use a graphics card, or a one-step model and small pictures.** Nothing newer was measured.
On a Mac short of memory and swamped by other programs the same six steps once took 129 s, with stops of up to 5 s in the game: test on
the weakest computer you mean to support.

Loading SDXS took 2 to 5 s when the disk was free and over a minute when it was not: most of it is reading the file. SD 1.5
(1.7 GB) took 67 s or more on the busy PC. The first picture after loading is slower.

**The game's own frames** stayed at 60 per second while SDXS worked (GTX 1050: none of 128 took longer than 50 ms, M1: none of 47). With
SD 1.5 on the GTX 1050 it was 1 frame of 4028. On integrated graphics the game and the model share one chip: expect
to notice it.

[docs/MEMORY.md](docs/MEMORY.md) says what each setup needs.

## Platforms

| Platform | Runs on | Tested |
|---|---|---|
| Windows x64 | Vulkan, processor | Autotest passes on a GeForce GTX 1050. Intel graphics: only the command line tool |
| macOS 13+, Apple silicon | Metal, processor | Autotest passes on an M1 |
| macOS 13+, Intel | processor | Built, never run |
| Linux x64 | Vulkan, processor | Autotest passes on the processor, with SDXS. The Vulkan part has never met a real graphics card there |
| iOS 15+ | Metal, processor | Autotest 87/0 on an iPhone 13 (iOS 27.2.1, 2026-12-13) with SDXS: a 512 x 512 picture in 4.7 s on Metal. Also passes in the simulator, on the processor |
| Android arm64 | processor | Autotest 88/0 on a Pixel 9 (Android 17, 2026-12-22) with SDXS: a 256 x 256 picture in 4.9 s on 7 threads, no frame over 50 ms. Also passes on an Android 15 emulator |
| HTML5 and the rest | no | `sd_is_supported()` is false and every call answers `SDError.Unsupported` |

AMD cards, newer GeForce cards and Windows on ARM were not tried. **On phones** think twice: the app carries a model of 650 MB or more, needs
over 1 GB of free memory, and Android works on the processor alone.

## The demo

`source/GMStableDiffusion_gml` has two pages.

**The sketchbook.** Draw something with crayons, say what it is, and the model paints it: the picture appears step by step, with the
drawing taped to it. Six example drawings are included. It needs SD 1.5 with the LCM LoRA ([docs/MODELS.md](docs/MODELS.md)); with SDXS alone the
model only follows the words.

![Six paintings the demo's model made from crayon drawings](docs/pictures/paintings.jpg)

- Each painting is 896 x 512, 10 steps at a strength of 0.64 to 0.72, and took 31 to 39 s on the Mac mini M1. The castle took 128 s on a GeForce GTX 1050 from 2016.
- The seeds of the six examples were picked from three or four tries each. Other seeds give other paintings, some weaker: letters that
  mean nothing, a second ship, a planet without its ring.
- **Flat colours give flat paintings.** The demo puts a little grain over the drawing before the model gets it
  (`sd_book_for_model`) and asks for an oil painting. Together they turned clip art into scenes; we didn't measure them apart.
- **Strength decides who wins.** Around 0.6 the painting keeps the drawing's shapes, from 0.72 on the model starts to move things.

**Draw your own item.** Sketch a shape, pick what it should be, and the sketch becomes an item in your bag, without its background.
`sd_image_remove_background` only knows plain backgrounds: ask for a white one in the prompt. A shadow or a gradient is partly left over.

The Igor config `Autotest` runs the tests instead, and `tools/mac/sd_show_mac.sh` films the sketchbook: [docs/TESTING.md](docs/TESTING.md).

## Not included

- No content filter. Read the last points of [docs/MODELS.md](docs/MODELS.md) before players type their own prompts.
- No video, no upscaling, no training.
- stable-diffusion.cpp can also run SDXL, SD 3.5, Flux, Z-Image and Qwen-Image. The options for them are there, but they are not tested
  here.

## The Mac library: build it once

`libGMStableDiffusion.dylib` is **not in this repository**. It is 111 MB, and GitHub refuses files over 100 MB. It is that big because
it holds two complete builds, one for Apple silicon (with Metal) and one for Intel Macs. Every other platform's library is
included. Without this file the extension doesn't work in macOS games; the other platforms don't need it.

You need a Mac with Xcode's command line tools (`xcode-select --install`), CMake, Ninja and git. Then, in this
repository's folder:

```
bash tools/mac/build.sh
```

It downloads stable-diffusion.cpp in the version this extension was tested with, applies our patches, builds both halves, joins and signs
them, and puts the file where GameMaker looks for it:
`source/GMStableDiffusion_gml/extensions/GMStableDiffusion/libGMStableDiffusion.dylib`. Expect several minutes.

Only for Apple silicon: `bash tools/mac/build.sh arm64`. That is faster and gives a smaller file. If you build your game from Windows
with a Mac over the network, copy the file into that same folder on the Windows computer.

## Support

GMStableDiffusion is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

GMStableDiffusion: free to use, also in games you sell. Your game's credits must say "Uses GMStableDiffusion by Kaguva". See [LICENSE](LICENSE).
What the libraries contain: [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). Models have their own
licences.
