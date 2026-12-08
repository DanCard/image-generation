# Local Image Generation (`stable-diffusion.cpp` + ROCm `gfx1151`)

Local text-to-image and image-editing setup using [stable-diffusion.cpp](https://github.com/leejet/stable-diffusion.cpp) compiled natively for AMD Strix Halo (`gfx1151`) with ROCm (`hipBLASLt` + `rocWMMA` Flash Attention) and **Qwen-Image-2.1 Turbo**.

## Quick Start

### 1. Command Line (`./generate.sh`)

```bash
# Text-to-image (saves a timestamped 1024x1024 PNG into outputs/)
./generate.sh "a red fox in snowy mountains at sunrise, 35mm photography"

# Custom resolution (width and height must be divisible by 32) and output path
./generate.sh "neon cyberpunk street sign saying 'ROCm Ready'" -W 1280 -H 768 -o outputs/neon.png

# Set a specific seed for reproducibility
./generate.sh "isometric miniature greenhouse, soft daylight" --seed 42 -o outputs/greenhouse.png

# Image editing (automatically loads the Qwen3-VL vision encoder when -r is passed)
./generate.sh "change the sign text to 'Hello World'" -r outputs/test_qwen21_turbo.png -o outputs/edited.png

# Multi-reference editing (repeat -r)
./generate.sh "combine the subject from the first image into the setting of the second" -r img1.png -r img2.png -o outputs/combined.png

# Native transparent PNG (RGBA) — use the official prompt wrapper
./generate.sh "This is an RGBA image with transparency. A cute watercolor owl. The image has alpha channel and the background is transparent." -o outputs/owl_rgba.png
```

> **Tip:** Save RGBA outputs as `.png` or `.webp` (`.jpg` drops the alpha channel).

### 2. Local Web UI (`./serve.sh`)

Starts `sd-server` with the built-in browser UI and keeps the model weights loaded in VRAM across generations:

```bash
./serve.sh
# Open http://127.0.0.1:1234
```

## Directory Layout

```text
image-generation/
├── generate.sh                   # CLI wrapper for Qwen-Image-2.1 Turbo (T2I & editing)
├── serve.sh                      # Starts sd-server Web UI on http://127.0.0.1:1234
├── outputs/                      # Generated images
├── models/
│   ├── diffusion_models/
│   │   └── qwen_image_2.1_turbo_int8_convrot.safetensors
│   ├── vae/
│   │   └── qwen_image_2.1_vae_bf16.safetensors
│   └── text_encoders/
│       ├── Qwen3VL-8B-Instruct-Q4_K_M.gguf
│       └── mmproj-Qwen3VL-8B-Instruct-F16.gguf
└── stable-diffusion.cpp/         # Source checkout & ROCm build (build/bin/sd-cli, sd-server)
```

## Model Notes & Licensing

- **Repository license:** The scripts and documentation in this repository are released into the public domain under [The Unlicense](LICENSE).
- **Qwen-Image-2.1 Turbo** runs in **8 steps** with `--sigmas qwen-image-2.1-turbo --cfg-scale 1.0 --sampling-method euler` (~35–40s total for 1024×1024 on Radeon 8060S).
- **Model weights license:** Qwen-Image-2.1 weights are under the **Qwen Research License** (non-commercial). For Apache 2.0 commercial-friendly alternatives supported by the same `sd-cli` binary, see `stable-diffusion.cpp/docs/models/` (e.g., **Z-Image-Turbo** or **FLUX.2 Klein 4B**).
- **VAE compatibility:** Always use `qwen_image_2.1_vae_bf16.safetensors` with Qwen-Image-2.1; older Qwen-Image / Wan VAEs are not interchangeable.

## Updating & Rebuilding `stable-diffusion.cpp`

```bash
cd stable-diffusion.cpp
git pull --ff-only
git submodule update --init --recursive

export ROCM_PATH=/opt/rocm/core
export PATH="$ROCM_PATH/bin:$PATH"

cmake -S . -B build -G Ninja \
  -DCMAKE_BUILD_TYPE=Release \
  -DSD_HIPBLAS=ON \
  -DGPU_TARGETS=gfx1151 \
  -DAMDGPU_TARGETS=gfx1151 \
  -DGGML_HIP_ROCWMMA_FATTN=ON

cmake --build build --parallel "$(nproc)"
```
