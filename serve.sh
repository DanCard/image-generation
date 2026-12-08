#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SD_SERVER="$DIR/stable-diffusion.cpp/build/bin/sd-server"
MODELS="$DIR/models"
OUT_DIR="$DIR/outputs"

mkdir -p "$OUT_DIR"

echo "Starting sd-server Web UI at http://127.0.0.1:1234"
exec "$SD_SERVER" \
  --listen-ip 127.0.0.1 \
  --listen-port 1234 \
  --model-dir "$MODELS" \
  --output-dir "$OUT_DIR" \
  --dgl-dir "$DIR/stable-diffusion.cpp/docs/dgl" \
  --diffusion-model "$MODELS/diffusion_models/qwen_image_2.1_turbo_int8_convrot.safetensors" \
  --vae "$MODELS/vae/qwen_image_2.1_vae_bf16.safetensors" \
  --llm "$MODELS/text_encoders/Qwen3VL-8B-Instruct-Q4_K_M.gguf" \
  --llm_vision "$MODELS/text_encoders/mmproj-Qwen3VL-8B-Instruct-F16.gguf" \
  "$@"
