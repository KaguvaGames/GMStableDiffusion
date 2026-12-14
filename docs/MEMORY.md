# Memory

All numbers are MB (1048576 bytes). Plain numbers were measured with the pinned stable-diffusion.cpp on a Mac (Metal) at 128 x 128 and
512 x 512; those with ~ are calculated from them, because this memory grows with the number of pixels.

## What a picture needs

`memory = model files + working memory`

| Part | 256 x 256 | 512 x 512 | 1024 x 1024 |
|---|---|---|---|
| The steps (SDXS, SD 1.5) | ~35 | 130 | ~500 |
| Turning it into pixels: tiny decoder (TAESD, or inside SDXS) | ~120 | 480 | ~1920 |
| Turning it into pixels: the full VAE of SD 1.5 | ~416 | **1664** | ~6660 |

The steps and the decoder never need their memory at the same time. When the decoder's part is not free, the library decodes in
tiles by itself: slower, but with a few hundred MB. `tiled_decoding = true` asks for that from the start.

| Setup at 512 x 512 | The whole game's memory, at its highest |
|---|---|
| SDXS Q8, processor | 1250 |
| SDXS Q8, Metal (Apple M1, memory shared with the graphics) | 990 |
| SDXS Q8, Vulkan (GTX 1050) | 1800, part of it on the card |
| SD 1.5 Q8 + LCM LoRA + tiny decoder, Metal | 1490 to 1650 |
| SD 1.5 Q8 + LCM LoRA + tiny decoder, Vulkan (GTX 1050) | 2500 to 3000, part of it on the card |
| SD 1.5 Q8 + ControlNet (fp16, 690 MB more) | not measured, about 700 more |

A game should have **twice** that free on the player's computer: count on 4 GB of memory for SDXS and 8 GB for SD 1.5.
A graphics card with 2 GB runs both (tested), but SD 1.5 does not fit there at once: parts of it travel to the card again for every
step. 4 GB or more avoids that.

## Graphics cards: room for the game

On Windows and Linux a card's memory is shared with the game's own textures and with every open program. When a card is full, Windows
moves things in and out in the middle of the work, single operations take seconds, and after two seconds Windows restarts the card.
So the extension leaves a quarter of the card free (384 to 1536 MB). `max_vram` sets your own limit: lower it when your game has large
textures. A limit that is too low ends a job with an error that names both numbers.

If a card is restarted all the same, the job and its model end with an error, the game goes on, and that card is not used again before
the game restarts. Load the model with `device = "cpu"` then.

## What is checked

- **`sd_model_load`** compares the size of the files, plus what a tiny picture needs, with the free memory (and the free memory of the
  graphics card). Too little: `SDError.OutOfMemory`, before anything is loaded, with both numbers in the message. macOS compresses idle
  programs, so there the check counts on half as much again as `sd_get_memory().available`.
- **`sd_generate`** checks the working memory for its size in the same way: 4096 x 4096 is refused at once.
- **When memory gets tight**, the library lets parts of the model go and reads them from the file again for the next picture: on an
  Android emulator with 2.5 GB the game stayed near 300 MB between pictures.
- **While it works**, a failed allocation ends the job with an error and the game goes on.
- `SDModelOptions.check_memory = false` turns the first two off. On Linux and macOS the system may then end the game instead.

`sd_estimate_memory(path, width, height)` gives the same guess before you load, for example to choose a model or to warn the player.

## Using less

| | Saves | Costs |
|---|---|---|
| `tiny_decoder_path` | over 1 GB at 512 x 512 | a little sharpness |
| A smaller picture, then `sd_image_resize` or the sprite drawn larger | the most | detail. Models are trained for one size: SD 1.5 makes odd pictures far below 512 |
| A smaller quantization of the model (Q4 instead of Q8) | about 40% of the model | a little quality |
| `max_vram` | keeps graphics memory for the game | speed |
| `keep_in_ram` | the model waits outside the graphics card | speed |
| `sd_model_unload_weights` | everything but the model's description, until the next picture | loading again: 1 to 6 s |
