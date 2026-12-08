#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SD_CLI="$DIR/stable-diffusion.cpp/build/bin/sd-cli"
MODELS="$DIR/models"
OUT_DIR="$DIR/outputs"

if [[ $# -lt 1 ]]; then
  cat <<EOF
Usage:
  ./generate.sh "your prompt here" [extra sd-cli flags...]

Examples:
  ./generate.sh "a red fox in snowy mountains, 35mm photography"
  ./generate.sh "a cozy cafe sign reading 'Open 24/7'" -W 1280 -H 768 -o outputs/cafe.png
  ./generate.sh "change the text to 'Hello World'" -r outputs/test_qwen21_turbo.png -o outputs/edited.png
  ./generate.sh "This is an RGBA image with transparency. A cute pixel art dragon. The image has alpha channel and the background is transparent." -o outputs/dragon_rgba.png
EOF
  exit 1
fi

PROMPT="$1"
shift

mkdir -p "$OUT_DIR"

EXTRA_ARGS=()
HAS_OUTPUT=0
HAS_REF=0
HAS_WIDTH=0
HAS_HEIGHT=0

for arg in "$@"; do
  case "$arg" in
    -o|--output) HAS_OUTPUT=1 ;;
    -r|--ref-image) HAS_REF=1 ;;
    -W|--width) HAS_WIDTH=1 ;;
    -H|--height) HAS_HEIGHT=1 ;;
  esac
done

if [[ $HAS_REF -eq 1 ]]; then
  EXTRA_ARGS+=(--llm_vision "$MODELS/text_encoders/mmproj-Qwen3VL-8B-Instruct-F16.gguf")
fi
if [[ $HAS_WIDTH -eq 0 ]]; then
  EXTRA_ARGS+=(-W 1024)
fi
if [[ $HAS_HEIGHT -eq 0 ]]; then
  EXTRA_ARGS+=(-H 1024)
fi
if [[ $HAS_OUTPUT -eq 0 ]]; then
  TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
  EXTRA_ARGS+=(-o "$OUT_DIR/img_${TIMESTAMP}.png")
fi

exec "$SD_CLI" \
  --diffusion-model "$MODELS/diffusion_models/qwen_image_2.1_turbo_int8_convrot.safetensors" \
  --vae "$MODELS/vae/qwen_image_2.1_vae_bf16.safetensors" \
  --llm "$MODELS/text_encoders/Qwen3VL-8B-Instruct-Q4_K_M.gguf" \
  --sigmas qwen-image-2.1-turbo \
  --steps 8 \
  --cfg-scale 1.0 \
  --sampling-method euler \
  -p "$PROMPT" \
  "${EXTRA_ARGS[@]}" \
  "$@"
