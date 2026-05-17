#!/bin/bash
# MAIK AI - Deinstaller
# Entfernt Container, Volumes, Branding, Launcher. Ollama/Docker/Chromium bleiben optional.

set -e

YELLOW='\033[1;33m'
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${YELLOW}MAIK AI Deinstallation${NC}"
echo ""
read -p "MAIK AI komplett entfernen? (yes/N) " confirm
[[ "$confirm" == "yes" ]] || { echo "Abgebrochen."; exit 0; }

echo -e "${GREEN}>>> Container stoppen + entfernen...${NC}"
sudo docker rm -f open-webui openedai-speech 2>/dev/null || true

echo -e "${GREEN}>>> Docker-Volume (Chats, Settings) entfernen...${NC}"
sudo docker volume rm open-webui-data 2>/dev/null || true

echo -e "${GREEN}>>> Docker-Images entfernen...${NC}"
sudo docker rmi ghcr.io/open-webui/open-webui:cuda 2>/dev/null || true
sudo docker rmi ghcr.io/matatonic/openedai-speech-min 2>/dev/null || true

echo -e "${GREEN}>>> Branding und TTS-Stimmen entfernen...${NC}"
sudo rm -rf /opt/maik-ai /opt/maik-ai-tts

echo -e "${GREEN}>>> Desktop-Launcher entfernen...${NC}"
rm -f "$HOME/.local/share/applications/maik-ai.desktop"
rm -f "$HOME/.local/share/icons/maik-ai.png"
rm -f "$HOME"/.local/share/icons/hicolor/*/apps/maik-ai.png 2>/dev/null
rm -f "$HOME/Schreibtisch/MAIK AI.desktop" 2>/dev/null
rm -f "$HOME/Desktop/MAIK AI.desktop" 2>/dev/null
sudo rm -f /usr/local/bin/maik-ai
rm -rf "$HOME/snap/chromium/common/maik-ai-browser" 2>/dev/null

echo ""
read -p "Auch Ollama-Modelle (Qwen 14B, ~13 GB) entfernen? (yes/N) " rmollama
if [[ "$rmollama" == "yes" ]]; then
  ollama rm qwen2.5:14b 2>/dev/null || true
  ollama rm qwen2.5:7b 2>/dev/null || true
  ollama rm nomic-embed-text:latest 2>/dev/null || true
fi

read -p "Auch Ollama Service deinstallieren? (yes/N) " rmsvc
if [[ "$rmsvc" == "yes" ]]; then
  sudo systemctl stop ollama
  sudo systemctl disable ollama
  sudo rm -rf /etc/systemd/system/ollama.service.d
  sudo rm -f /etc/systemd/system/ollama.service
  sudo rm -f /usr/local/bin/ollama
  sudo rm -rf /usr/share/ollama
fi

echo -e "${GREEN}MAIK AI entfernt.${NC}"
