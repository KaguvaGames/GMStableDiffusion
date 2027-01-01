# Models and their licences

GMStableDiffusion contains no model. The game brings one, and the model's own licence decides what the game may do with
it. Licences below were read on the models' Hugging Face pages on 2026-12-12. This is a guide, not legal advice: read the
licence itself before you sell a game, because authors change them.

## Tested here

| Files | Size | Settings | Licence |
|---|---|---|---|
| **SDXS 512** Q8: [concedo/sdxs-512-tinySDdistilled-GGUF](https://huggingface.co/concedo/sdxs-512-tinySDdistilled-GGUF) (has its own tiny decoder) | 651 MB | `steps = 1; cfg_scale = 1; sampler = "euler";` | openrail++ |
| **Stable Diffusion 1.5** Q8: [second-state/stable-diffusion-v1-5-GGUF](https://huggingface.co/second-state/stable-diffusion-v1-5-GGUF), file `stable-diffusion-v1-5-pruned-emaonly-Q8_0.gguf` | 1682 MB | `steps = 20; cfg_scale = 7;` | creativeml-openrail-m |
| **LCM LoRA** for SD 1.5: [latent-consistency/lcm-lora-sdv1-5](https://huggingface.co/latent-consistency/lcm-lora-sdv1-5), `pytorch_lora_weights.safetensors` | 128 MB | with SD 1.5: `steps = 4 .. 8; cfg_scale = 1 .. 2; sampler = "lcm";` | openrail++ |
| **TAESD**, the tiny decoder for SD 1.x: [madebyollin/taesd](https://huggingface.co/madebyollin/taesd), `diffusion_pytorch_model.safetensors` | 9 MB | `SDModelOptions.tiny_decoder_path` | MIT |

All four download without an account. The demo and the autotest look for them under these names, in the folder `models` of
the game's save folder or in the folder that the environment variable `GMSD_MODELS` names:

`sdxs-512-q8.gguf`, `sd15-q8.gguf`, `lcm-lora-sd15.safetensors`, `taesd.safetensors`

**Which one?** SDXS makes a picture in one step, so it is the only one that is bearable without a graphics card. Its
pictures are simple and it follows long prompts badly, and it **cannot start from a picture**: it only knows the way from pure noise,
so `init_image` is ignored at one step and more steps give mud. SD 1.5 with the LCM LoRA and the tiny decoder is clearly better and
still quick on a graphics card. For image to image use this one: `strength = 0.5 .. 0.8`.

**SDXS for trying things out, SD 1.5 + LCM for a game you sell.** SDXS's licence is openrail++, but its authors write on
[IDKiro/sdxs-512-0.9](https://huggingface.co/IDKiro/sdxs-512-0.9) (read 2026-12-31) that this version was distilled from SD Turbo,
whose page gives no licence and sends commercial users to Stability AI, and that they held back version 1.0 "to avoid some possible
commercial and copyright risks". So it is not clear that SDXS is as free as its licence says. Use it to try the extension and on
machines without a graphics card while you develop; for a game that is sold, we recommend Stable Diffusion 1.5 with the LCM LoRA and
TAESD (CreativeML OpenRAIL-M: the licensor claims no rights in the pictures, section 6; the use rules of section 5 apply).

## What the licences allow in a commercial game

| Licence | Models | Sell the game with it inside? | You have to |
|---|---|---|---|
| Apache 2.0, MIT | [FLUX.1-schnell](https://huggingface.co/black-forest-labs/FLUX.1-schnell) (account needed to download), [FLUX.2-klein-4B](https://huggingface.co/black-forest-labs/FLUX.2-klein-4B), [Z-Image-Turbo](https://huggingface.co/Tongyi-MAI/Z-Image-Turbo), [Qwen-Image](https://huggingface.co/Qwen/Qwen-Image), TAESD | **Yes** | Ship the licence text and the notices |
| CreativeML OpenRAIL-M, OpenRAIL++-M | SD 1.5, SDXS, [SDXL 1.0](https://huggingface.co/stabilityai/stable-diffusion-xl-base-1.0), [SDXL-Lightning](https://huggingface.co/ByteDance/SDXL-Lightning), LCM LoRAs, [ControlNet 1.1](https://huggingface.co/lllyasviel/ControlNet-v1-1) (OpenRAIL) | **Yes, with rules** | Ship the licence, say if you changed the model, and bind your players to the same list of forbidden uses (harm to minors, defamation, medical advice and others): put that list in your game's terms |
| Stability AI Community License | [SDXL-Turbo](https://huggingface.co/stabilityai/sdxl-turbo), [SD 3.5](https://huggingface.co/stabilityai/stable-diffusion-3.5-medium) (account needed) | **Only below 1 million US dollars of yearly revenue** (you and your affiliates), and after registering with Stability AI | Register, ship the licence and its notice, show "Powered by Stability AI". Above the limit: buy a licence |
| FLUX.1 [dev] Non-Commercial License | [FLUX.1-dev](https://huggingface.co/black-forest-labs/FLUX.1-dev) and models made from it | **No**, not without a paid licence | |
| None stated | [SD-Turbo](https://huggingface.co/stabilityai/sd-turbo) (its page sends commercial users to stability.ai/license), [Hyper-SD](https://huggingface.co/ByteDance/Hyper-SD) | **Treat as no** | Ask the author |

- **Fine-tuned models and LoRAs from sharing sites** have their own terms on top of the base model's, often "no selling" or
  "credit me". Check each one, and what it was trained on: a LoRA of a film character does not give you the character.
- **A converted file** (GGUF, fp16) keeps the licence of the original.
- **Let the player download the model** instead of shipping it: the game stays small and the player gets it from the author. You
  still choose and offer it, so the same rules apply.
- **Stores ask about this.** Steam's content survey asks about AI content that is made while the game runs, and wants to know
  how you stop illegal content. GMStableDiffusion has no filter. Keep the prompt in the game's hands where you can (buttons
  like the demo's, and a few checked words), and don't show pictures of one player to others without moderation.

## Other model families

stable-diffusion.cpp reads many more: SDXL, SD 3.5, Flux, Z-Image, Qwen-Image. They come in parts (diffusion model, text
encoders, VAE): `SDModelOptions` has a path for each part. **They are not tested with GMStableDiffusion**; the files are 4 to
20 GB and want a graphics card with 6 GB or more. Their settings are in the
[documentation of stable-diffusion.cpp](https://github.com/leejet/stable-diffusion.cpp/tree/master/docs).

Use `.gguf` or `.safetensors` from a place you trust. A `.ckpt` file is a Python pickle; the library only reads its numbers
and does not run it, but there is no reason to ship one.
