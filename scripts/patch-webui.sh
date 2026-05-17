#!/bin/bash
# Optional: Entfernt den "(Open WebUI)" Suffix aus dem Fenstertitel
# Hinweis: Dies modifiziert Open WebUI's Branding - nur fuer private Nutzung empfohlen.
set -e

PATCH_DIR="/opt/maik-ai/branding"
sudo mkdir -p "$PATCH_DIR"

echo ">>> env.py aus Container kopieren..."
sudo docker cp open-webui:/app/backend/open_webui/env.py "$PATCH_DIR/env.py"

echo ">>> Suffix-Logik entfernen..."
sudo sed -i "s|WEBUI_NAME += ' (Open WebUI)'|pass  # patched: no suffix|" "$PATCH_DIR/env.py"

echo ">>> Container mit gepatchter env.py neu starten..."
# Container stoppen
sudo docker stop open-webui

# Mit zusaetzlichem env.py-Mount neu erstellen (alle anderen Configs aus laufendem Container uebernehmen waere komplex,
# stattdessen: Inspect + re-create)
ENVPY="$PATCH_DIR/env.py"

# Container neu erstellen mit env.py-Mount zusaetzlich
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Den naechsten Container-Start (start-containers.sh) muss man jetzt mit dem ENVPY-Mount machen.
# Loesung: aktuelle Run-Args extrahieren + ergaenzen.
# Einfacher: Wir rufen start-containers.sh erneut auf und stellen sicher, dass die env.py-Mount-Variable gesetzt wird.

# Wir aendern start-containers.sh nicht zur Laufzeit - statt dessen direkt sed im Container:
sudo docker start open-webui
sleep 2
# Direkt sed im laufenden Container (bleibt bis Container neu erstellt wird)
sudo docker exec open-webui sed -i "s|WEBUI_NAME += ' (Open WebUI)'|pass  # patched: no suffix|" /app/backend/open_webui/env.py 2>/dev/null || true
sudo docker exec open-webui sh -c "rm -f /app/backend/open_webui/__pycache__/env.cpython-*.pyc" 2>/dev/null || true
sudo docker restart open-webui

# Warten
for i in $(seq 1 30); do
  if curl -fsS http://localhost:3000/health >/dev/null 2>&1; then
    break
  fi
  sleep 3
done

echo ""
echo "Verifikation - Name aus API:"
curl -s http://localhost:3000/api/config | python3 -c "import sys,json; print(json.load(sys.stdin).get('name'))"
