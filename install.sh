#!/bin/bash
# MAIK AI - Master Installer
# Installiert alle Abhängigkeiten und richtet MAIK AI vollständig ein.

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Farben für Ausgabe
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

print_header() {
  echo ""
  echo -e "${BLUE}================================================${NC}"
  echo -e "${BLUE}  $1${NC}"
  echo -e "${BLUE}================================================${NC}"
}

print_step() {
  echo -e "${GREEN}>>> $1${NC}"
}

print_warn() {
  echo -e "${YELLOW}!!! $1${NC}"
}

print_error() {
  echo -e "${RED}XXX $1${NC}"
}

# === Pruefungen ===
print_header "MAIK AI Installation"

if [ "$EUID" -eq 0 ]; then
  print_error "Bitte nicht als root ausfuehren - das Script ruft sudo selber auf wo noetig."
  exit 1
fi

if [ ! -f /etc/os-release ]; then
  print_error "Keine /etc/os-release gefunden - vermutlich kein Linux."
  exit 1
fi

. /etc/os-release
case "$ID" in
  ubuntu|pop|debian|linuxmint)
    print_step "Erkanntes System: $PRETTY_NAME"
    ;;
  *)
    print_warn "Nicht getestet auf $PRETTY_NAME - Installation kann fehlschlagen."
    read -p "Trotzdem fortfahren? (y/N) " yn
    [[ "$yn" =~ ^[Yy]$ ]] || exit 1
    ;;
esac

# NVIDIA GPU pruefen
if ! command -v nvidia-smi >/dev/null 2>&1; then
  print_error "Keine NVIDIA-Treiber gefunden. Bitte zuerst NVIDIA-Treiber installieren."
  exit 1
fi

VRAM_MB=$(nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits | head -1)
print_step "GPU: $(nvidia-smi --query-gpu=name --format=csv,noheader | head -1) (${VRAM_MB} MB VRAM)"
if [ "$VRAM_MB" -lt 7500 ]; then
  print_warn "Weniger als 8 GB VRAM - kleinere Modelle empfohlen."
fi

# Disk pruefen
FREE_GB=$(df -BG / | tail -1 | awk '{print $4}' | tr -d 'G')
if [ "$FREE_GB" -lt 25 ]; then
  print_error "Nur ${FREE_GB} GB frei auf /. Mindestens 25 GB benoetigt."
  exit 1
fi
print_step "Disk frei: ${FREE_GB} GB"

# === Einzelne Setup-Schritte ===
print_header "1/6: Docker + NVIDIA Container Toolkit"
bash "$SCRIPT_DIR/scripts/install-docker.sh"

print_header "2/6: Ollama + Modelle"
bash "$SCRIPT_DIR/scripts/install-ollama.sh"
bash "$SCRIPT_DIR/scripts/pull-models.sh"

print_header "3/6: TTS-Stimmen herunterladen"
bash "$SCRIPT_DIR/scripts/download-tts-voices.sh"

print_header "4/6: Container starten (Open WebUI + TTS)"
bash "$SCRIPT_DIR/scripts/start-containers.sh"

print_header "5/6: Open WebUI Branding-Patch (Suffix entfernen)"
bash "$SCRIPT_DIR/scripts/patch-webui.sh"

print_header "6/6: Desktop-Launcher anlegen"
bash "$SCRIPT_DIR/scripts/setup-launcher.sh"

# === Fertig ===
print_header "Installation erfolgreich!"
cat << 'EOF'

MAIK AI ist bereit. Drei Wege zum Starten:

1. Aktivitaeten-Uebersicht oeffnen -> "MAIK AI" suchen -> klicken
2. Terminal:  maik-ai
3. Browser:   http://localhost:3000

Beim ersten Start:
- Account anlegen (bleibt lokal!)
- Modell "qwen2.5:14b" auswaehlen
- Loslegen

Voice-Modus aktivieren: Chat-Settings -> Audio -> "Auto-Playback Response"

Viel Spass!
EOF
