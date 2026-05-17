#!/bin/bash
# Deutsche Piper-Stimmen herunterladen + voice_to_speaker.yaml installieren
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

TTS_BASE="/opt/maik-ai-tts"
VOICES_DIR="$TTS_BASE/voices"
CONFIG_DIR="$TTS_BASE/config"
BASE_URL="https://huggingface.co/rhasspy/piper-voices/resolve/v1.0.0/de/de_DE"

sudo mkdir -p "$VOICES_DIR" "$CONFIG_DIR"

download_voice() {
  local voice="$1"
  local quality="$2"
  local fname="de_DE-${voice}-${quality}"

  if [ -f "$VOICES_DIR/${fname}.onnx" ] && [ -f "$VOICES_DIR/${fname}.onnx.json" ]; then
    echo "  bereits da: $fname"
    return
  fi

  echo "  Lade $fname..."
  sudo curl -fsSL "$BASE_URL/${voice}/${quality}/${fname}.onnx" -o "$VOICES_DIR/${fname}.onnx"
  sudo curl -fsSL "$BASE_URL/${voice}/${quality}/${fname}.onnx.json" -o "$VOICES_DIR/${fname}.onnx.json"
}

echo ">>> Deutsche Piper-Stimmen herunterladen (~500 MB einmalig)..."
download_voice thorsten medium
download_voice thorsten high
download_voice kerstin low
download_voice pavoque low
download_voice eva_k x_low
download_voice ramona low

echo ""
echo ">>> voice_to_speaker.yaml installieren..."
sudo cp "$PROJECT_ROOT/branding/voice_to_speaker.yaml" "$CONFIG_DIR/voice_to_speaker.yaml"

echo ""
echo "TTS-Stimmen bereit unter $VOICES_DIR"
ls -lh "$VOICES_DIR" | tail -n +2
