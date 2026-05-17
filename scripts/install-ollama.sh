#!/bin/bash
# Ollama installieren + fuer Docker-Container erreichbar machen
set -e

if ! command -v ollama >/dev/null 2>&1; then
  echo ">>> Ollama installieren..."
  curl -fsSL https://ollama.com/install.sh | sh
else
  echo ">>> Ollama bereits installiert: $(ollama --version)"
fi

# Override damit Ollama auf 0.0.0.0 hoert (sonst kommt Docker-Container nicht ran)
OVERRIDE_DIR="/etc/systemd/system/ollama.service.d"
OVERRIDE_FILE="$OVERRIDE_DIR/override.conf"

if ! sudo grep -q "OLLAMA_HOST=0.0.0.0" "$OVERRIDE_FILE" 2>/dev/null; then
  echo ">>> Ollama-Override fuer Docker-Erreichbarkeit anlegen..."
  sudo mkdir -p "$OVERRIDE_DIR"
  sudo tee "$OVERRIDE_FILE" > /dev/null << 'EOF'
[Service]
Environment="OLLAMA_HOST=0.0.0.0:11434"
Environment="OLLAMA_ORIGINS=*"
EOF
  sudo systemctl daemon-reload
  sudo systemctl restart ollama
  sleep 2
else
  echo ">>> Ollama-Override schon vorhanden"
fi

# Verifizieren
if curl -fsS http://localhost:11434 >/dev/null 2>&1; then
  echo "Ollama erreichbar auf http://localhost:11434"
else
  echo "WARN: Ollama nicht erreichbar - bitte 'systemctl status ollama' pruefen"
  exit 1
fi
