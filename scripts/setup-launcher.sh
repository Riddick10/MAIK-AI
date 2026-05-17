#!/bin/bash
# Desktop-Launcher fuer MAIK AI anlegen
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
USER_HOME="$HOME"

ICON_DIR="$USER_HOME/.local/share/icons"
HICOLOR="$ICON_DIR/hicolor"
APP_DIR="$USER_HOME/.local/share/applications"

mkdir -p "$ICON_DIR" "$APP_DIR"

# Icon installieren
echo ">>> Icon installieren..."
cp "$PROJECT_ROOT/branding/maik-ai-logo.png" "$ICON_DIR/maik-ai.png"
for size in 48x48 64x64 128x128 256x256 512x512; do
  mkdir -p "$HICOLOR/$size/apps"
  cp "$PROJECT_ROOT/branding/maik-ai-logo.png" "$HICOLOR/$size/apps/maik-ai.png"
done

# Chromium installieren (falls noetig)
if ! command -v chromium-browser >/dev/null 2>&1 && ! command -v chromium >/dev/null 2>&1; then
  echo ">>> Chromium installieren (fuer App-Mode)..."
  sudo apt-get install -y chromium 2>/dev/null || sudo apt-get install -y chromium-browser
fi

CHROMIUM_BIN=""
for b in /usr/bin/chromium-browser /usr/bin/chromium /snap/bin/chromium; do
  [ -x "$b" ] && CHROMIUM_BIN="$b" && break
done

if [ -z "$CHROMIUM_BIN" ]; then
  echo "!!! Kein Chromium gefunden - Launcher nutzt Firefox-Fallback"
  CHROMIUM_BIN="/usr/bin/firefox"
  APP_FLAG="--new-window"
  PROFILE_PATH=""
else
  # Snap-Chromium braucht Profil-Pfad unter ~/snap/chromium/common/
  if [ "$CHROMIUM_BIN" = "/snap/bin/chromium" ] || readlink -f "$CHROMIUM_BIN" 2>/dev/null | grep -q snap; then
    PROFILE_PATH="$USER_HOME/snap/chromium/common/maik-ai-browser"
  else
    PROFILE_PATH="$USER_HOME/.config/maik-ai-browser"
  fi
  APP_FLAG="--app=http://localhost:3000 --class=maik-ai --name=maik-ai --user-data-dir=$PROFILE_PATH"
fi

# Wrapper-Script
echo ">>> Launcher-Wrapper anlegen..."
sudo tee /usr/local/bin/maik-ai > /dev/null << EOF
#!/bin/bash
# MAIK AI Launcher
if ! docker ps --filter name=open-webui --filter status=running -q | grep -q .; then
  notify-send "MAIK AI" "Starte Container..." 2>/dev/null || true
  docker start open-webui >/dev/null 2>&1 || sudo docker start open-webui >/dev/null 2>&1 || true
  for i in 1 2 3 4 5 6 7 8 9 10; do
    if curl -fsS http://localhost:3000/health >/dev/null 2>&1; then break; fi
    sleep 1
  done
fi
mkdir -p "$PROFILE_PATH" 2>/dev/null || true
exec $CHROMIUM_BIN $APP_FLAG
EOF
sudo chmod +x /usr/local/bin/maik-ai

# .desktop Datei
echo ">>> .desktop Datei erstellen..."
cat > "$APP_DIR/maik-ai.desktop" << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=MAIK AI
GenericName=Lokale KI
Comment=Deine private lokale KI - chatten, Dokumente fuettern, sprechen
Exec=/usr/local/bin/maik-ai
Icon=$ICON_DIR/maik-ai.png
Terminal=false
Categories=Network;Chat;Utility;
Keywords=AI;KI;chat;llm;ollama;assistant;
StartupNotify=true
StartupWMClass=maik-ai
EOF
chmod +x "$APP_DIR/maik-ai.desktop"

# Cache aktualisieren
gtk-update-icon-cache -f -t "$HICOLOR" 2>/dev/null || true
update-desktop-database "$APP_DIR" 2>/dev/null || true

echo ""
echo "Launcher installiert:"
echo "  Wrapper:     /usr/local/bin/maik-ai"
echo "  .desktop:    $APP_DIR/maik-ai.desktop"
echo "  Icon:        $ICON_DIR/maik-ai.png"
echo "  Browser:     $CHROMIUM_BIN"
