#!/bin/bash
# Open WebUI + TTS Server starten mit komplettem Branding & Konfiguration
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# === Konfiguration (anpassbar) ===
WEBUI_PORT="${WEBUI_PORT:-3000}"
TTS_PORT="${TTS_PORT:-8000}"
WHISPER_MODEL="${WHISPER_MODEL:-small}"
WEBUI_NAME="${WEBUI_NAME:-MAIK AI}"
LOCALE="${LOCALE:-de-DE}"

# === Branding-Dateien nach /opt kopieren (von dort mountet Docker) ===
BRANDING_DIR="/opt/maik-ai/branding"
sudo mkdir -p "$BRANDING_DIR"
sudo cp "$PROJECT_ROOT/branding/maik-ai-logo.png" "$BRANDING_DIR/favicon.png"
sudo cp "$PROJECT_ROOT/branding/custom.css" "$BRANDING_DIR/custom.css"

LOGO="$BRANDING_DIR/favicon.png"
CSS="$BRANDING_DIR/custom.css"

# === TTS Container (Piper) ===
echo ">>> openedai-speech (Piper TTS) Container starten..."
sudo docker rm -f openedai-speech 2>/dev/null || true
sudo docker run -d \
  --name openedai-speech \
  --restart always \
  -p "$TTS_PORT:8000" \
  -v /opt/maik-ai-tts/config:/app/config \
  -v /opt/maik-ai-tts/voices:/app/voices \
  ghcr.io/matatonic/openedai-speech-min

echo ">>> Warte auf TTS-Server..."
for i in $(seq 1 30); do
  if curl -fsS "http://localhost:$TTS_PORT/v1/models" >/dev/null 2>&1; then
    echo "TTS bereit nach ${i} Sekunden"; break
  fi
  sleep 2
done

# === Open WebUI Container ===
echo ""
echo ">>> Open WebUI (CUDA, mit Whisper) Container starten..."
sudo docker rm -f open-webui 2>/dev/null || true

sudo docker run -d \
  --name open-webui \
  --restart always \
  --gpus all \
  -p "$WEBUI_PORT:8080" \
  --add-host=host.docker.internal:host-gateway \
  -v open-webui-data:/app/backend/data \
  \
  -v "$LOGO":/app/build/favicon.png:ro \
  -v "$LOGO":/app/build/static/favicon.png:ro \
  -v "$LOGO":/app/build/static/favicon-96x96.png:ro \
  -v "$LOGO":/app/build/static/favicon-dark.png:ro \
  -v "$LOGO":/app/build/static/logo.png:ro \
  -v "$LOGO":/app/build/static/splash.png:ro \
  -v "$LOGO":/app/build/static/splash-dark.png:ro \
  -v "$LOGO":/app/build/static/apple-touch-icon.png:ro \
  -v "$LOGO":/app/build/static/web-app-manifest-192x192.png:ro \
  -v "$LOGO":/app/build/static/web-app-manifest-512x512.png:ro \
  \
  -v "$CSS":/app/build/static/custom.css:ro \
  -v "$CSS":/app/backend/open_webui/static/custom.css:ro \
  \
  -v "$LOGO":/app/backend/open_webui/static/favicon.png:ro \
  -v "$LOGO":/app/backend/open_webui/static/favicon-96x96.png:ro \
  -v "$LOGO":/app/backend/open_webui/static/favicon-dark.png:ro \
  -v "$LOGO":/app/backend/open_webui/static/logo.png:ro \
  -v "$LOGO":/app/backend/open_webui/static/splash.png:ro \
  -v "$LOGO":/app/backend/open_webui/static/splash-dark.png:ro \
  -v "$LOGO":/app/backend/open_webui/static/apple-touch-icon.png:ro \
  -v "$LOGO":/app/backend/open_webui/static/web-app-manifest-192x192.png:ro \
  -v "$LOGO":/app/backend/open_webui/static/web-app-manifest-512x512.png:ro \
  \
  -e OLLAMA_BASE_URL=http://host.docker.internal:11434 \
  -e WEBUI_NAME="$WEBUI_NAME" \
  -e DEFAULT_LOCALE="$LOCALE" \
  -e WHISPER_MODEL="$WHISPER_MODEL" \
  -e RAG_EMBEDDING_ENGINE=ollama \
  -e RAG_EMBEDDING_MODEL=nomic-embed-text:latest \
  -e RAG_OLLAMA_BASE_URL=http://host.docker.internal:11434 \
  -e ENABLE_RAG_WEB_SEARCH=true \
  -e AUDIO_TTS_ENGINE=openai \
  -e AUDIO_TTS_OPENAI_API_BASE_URL=http://host.docker.internal:8000/v1 \
  -e AUDIO_TTS_OPENAI_API_KEY=sk-local \
  -e AUDIO_TTS_MODEL=tts-1 \
  -e AUDIO_TTS_VOICE=alloy \
  -e AUDIO_TTS_SPLIT_ON=punctuation \
  ghcr.io/open-webui/open-webui:cuda

echo ">>> Warte auf Open WebUI..."
for i in $(seq 1 30); do
  if curl -fsS "http://localhost:$WEBUI_PORT/health" >/dev/null 2>&1; then
    echo "Open WebUI bereit nach ${i} Sekunden"; break
  fi
  sleep 3
done

echo ""
sudo docker ps --filter name=open-webui --filter name=openedai-speech --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
