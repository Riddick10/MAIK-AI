# MAIK AI

**Vollständig lokale, private KI-Assistentin für Linux mit NVIDIA-GPU.**

Chat · Spracheingabe · Sprachausgabe · Dokumenten-Upload (RAG) · Web-Suche — alles offline auf deinem PC.

![MAIK AI Logo](branding/maik-ai-logo.png)

---

## Was steckt drin?

- **Sprachmodell:** [Qwen 2.5 14B](https://ollama.com/library/qwen2.5) (lokal via Ollama)
- **Chat-Oberfläche:** [Open WebUI](https://github.com/open-webui/open-webui) (ChatGPT-Look)
- **Spracherkennung:** [Whisper](https://github.com/openai/whisper) (lokal, CUDA-beschleunigt)
- **Sprachausgabe:** [Piper](https://github.com/rhasspy/piper) (deutsche Stimmen, läuft auf CPU)
- **RAG:** Dokumenten-Upload mit nomic-embed-text
- **Branding:** MAIK AI Logo, deutsches UI, eigenes CSS

---

## Hardware-Anforderungen

| Komponente | Minimum | Empfohlen |
|---|---|---|
| **GPU** | NVIDIA mit 8 GB VRAM | RTX 3060 12 GB oder besser |
| **RAM** | 16 GB | 32 GB |
| **Disk** | 30 GB frei | 50 GB+ frei (SSD!) |
| **CPU** | 4 Cores, x86_64 | 6+ Cores |
| **OS** | Ubuntu 22.04+ / Pop!_OS / Debian | Pop!_OS 24.04 LTS |

---

## 📥 MAIK AI herunterladen & installieren

### Schritt 1: Voraussetzungen prüfen

Bevor du loslegst — kurzer Check ob dein System geeignet ist:

```bash
# NVIDIA-Treiber installiert?
nvidia-smi

# Wenn der Befehl nicht gefunden wird, zuerst NVIDIA-Treiber installieren:
# Pop!_OS / Ubuntu:
sudo apt install nvidia-driver-580 nvidia-utils-580
# Danach: PC neu starten

# Freier Speicherplatz prüfen (mindestens 30 GB auf /)
df -h /

# Linux-Distro prüfen
cat /etc/os-release
```

✅ **Voraussetzungen:**
- NVIDIA-GPU mit mindestens 8 GB VRAM (12 GB empfohlen)
- Aktueller NVIDIA-Treiber (570+)
- 30+ GB freier Speicher
- Ubuntu/Pop!_OS/Debian (andere Distros funktionieren evtl. auch, aber nicht getestet)
- Sudo-Rechte (wirst während der Installation gefragt)

---

### Schritt 2: Repository herunterladen

Du hast drei Möglichkeiten — wähle eine:

#### Option A: Mit Git (empfohlen — einfache Updates später)

```bash
# Git installieren falls noch nicht vorhanden
sudo apt install -y git

# Repository klonen
cd ~
git clone https://github.com/Riddick10/MAIK-AI.git
cd MAIK-AI
```

#### Option B: Als ZIP-Datei (ohne Git)

1. Gehe auf https://github.com/Riddick10/MAIK-AI
2. Klicke oben rechts auf den grünen **"Code"** Button
3. Wähle **"Download ZIP"**
4. Entpacke die ZIP-Datei
5. Im Terminal in den entpackten Ordner wechseln:

```bash
cd ~/Downloads/MAIK-AI-main
```

#### Option C: Mit GitHub CLI

```bash
gh repo clone Riddick10/MAIK-AI
cd MAIK-AI
```

---

### Schritt 3: Installation starten

```bash
# Installer ausführbar machen (sicherheitshalber)
chmod +x install.sh

# Installation starten
./install.sh
```

Das war's. Setz dich zurück, der Rest geht automatisch.

---

### Was passiert während der Installation?

Der Installer arbeitet **6 Schritte** ab und zeigt dir Fortschritt im Terminal:

| Schritt | Was passiert | Download | Dauer |
|---|---|---|---|
| **1/6** | Docker + NVIDIA Container Toolkit installieren | ~350 MB | 2–3 Min |
| **2/6** | Ollama + Qwen 2.5 14B + Embedding-Modell laden | ~13 GB | 5–15 Min |
| **3/6** | 6 deutsche Piper-TTS-Stimmen laden | ~500 MB | 1–2 Min |
| **4/6** | Open WebUI + TTS-Server Container starten | ~18 GB | 5–10 Min |
| **5/6** | Branding-Patch (Logo, deutsches UI) anwenden | – | 30 Sek |
| **6/6** | Desktop-Launcher mit MAIK AI Logo anlegen | – | 30 Sek |

**Gesamt:** ~32 GB Download, **20–30 Minuten** je nach Internetgeschwindigkeit.

Während der Installation wirst du **2× nach deinem sudo-Passwort gefragt** (für apt + docker).

---

### Schritt 4: Erster Start

Nach der erfolgreichen Installation siehst du:

```
================================================
  Installation erfolgreich!
================================================

MAIK AI ist bereit. Drei Wege zum Starten:

1. Aktivitäten-Übersicht öffnen -> "MAIK AI" suchen -> klicken
2. Terminal:  maik-ai
3. Browser:   http://localhost:3000
```

**Beim allerersten Aufruf:**

1. **Konto anlegen** — Name + Passwort (bleibt 100 % lokal auf deinem PC, kein Internet!)
2. Oben links Modell **`qwen2.5:14b`** auswählen
3. Auf **"Als Standard festlegen"** klicken (damit's immer ausgewählt ist)
4. **Loslegen** — tippen oder Mikro-Symbol für Sprache

---

### Probleme bei der Installation?

#### "nvidia-smi: command not found"
Du hast keinen NVIDIA-Treiber installiert. Auf Pop!_OS / Ubuntu:
```bash
sudo apt install -y nvidia-driver-580
sudo reboot
```

#### "permission denied while trying to connect to the Docker socket"
Nach Docker-Installation musst du dich **einmal ab- und wieder anmelden**, damit die docker-Gruppe greift. Oder einfach `sudo` vor den Befehl setzen.

#### "Failed to pull image"
Internetverbindung prüfen. Bei Bedarf Installer einfach erneut starten — er macht da weiter wo er aufgehört hat.

#### Installer bricht bei Ollama-Download ab
Bei langsamem Internet kann der Download des 9-GB-Modells fehlschlagen. Manuell nachholen:
```bash
ollama pull qwen2.5:14b
./install.sh   # nochmal komplett ausführen
```

#### MAIK AI öffnet sich nicht
Container-Status prüfen:
```bash
docker ps
# Sollte zeigen: open-webui (running) + openedai-speech (running)
```

Wenn beide laufen aber das Fenster nicht aufgeht:
```bash
maik-ai   # Im Terminal ausführen, dann siehst du Fehlermeldungen
```

---

### Installation überprüfen

Nach erfolgreichem Setup sollten diese Befehle alle "OK" liefern:

```bash
# Ollama läuft?
curl -s http://localhost:11434/api/tags | head -c 100

# Open WebUI läuft?
curl -s http://localhost:3000/health

# TTS läuft?
curl -s http://localhost:8000/v1/models | head -c 100

# Container-Status
docker ps --filter name=open-webui --filter name=openedai-speech
```

---

## Nach der Installation

- **Im Startmenü** nach **"MAIK AI"** suchen → klicken
- Oder im Terminal: `maik-ai`
- Oder im Browser: http://localhost:3000

Beim ersten Start: Account anlegen (bleibt lokal), Modell `qwen2.5:14b` wählen, los geht's.

---

## Verwendung

### 💬 Chatten
Einfach tippen — antwortet in 25–35 Tokens/Sek auf einer RTX 3060.

### 🎙️ Sprechen
Mikrofon-Symbol klicken → reden → wird mit Whisper transkribiert.

### 🔊 Vorlesen lassen
Lautsprecher-Symbol bei jeder Antwort → deutsche Piper-Stimme.
**Auto-Playback:** in Chat-Settings aktivieren für Hands-free-Modus.

### 📄 Dokumente füttern (RAG)
PDF/Word/TXT/Markdown in den Chat ziehen → MAIK AI durchsucht & nutzt als Kontext.

### 🌐 Web-Suche
In den Settings aktivieren falls gewünscht (DuckDuckGo, Google, Brave Search).

---

## Konfiguration

Alle wichtigen Einstellungen in `scripts/start-containers.sh`:

| Variable | Standard | Beschreibung |
|---|---|---|
| `OLLAMA_MODEL` | `qwen2.5:14b` | Sprachmodell |
| `WHISPER_MODEL` | `small` | Spracherkennungs-Modell (`tiny`, `base`, `small`, `medium`, `large-v3-turbo`) |
| `TTS_VOICE` | `alloy` (Thorsten Medium) | Standard-Stimme |
| `WEBUI_PORT` | `3000` | UI-Port |
| `TTS_PORT` | `8000` | TTS-API-Port |

---

## Verfügbare deutsche Stimmen

In MAIK AI → Settings → Audio → TTS Voice:

| Name | Stimme |
|---|---|
| `alloy` | Thorsten (m, mittlere Qualität, schnell) |
| `echo` | Thorsten (m, **höchste Qualität**) |
| `fable` | Kerstin (w) |
| `onyx` | Pavoque (m, tief) |
| `nova` | Eva K. (w, lebendig) |
| `shimmer` | Ramona (w) |

---

## Deinstallation

```bash
./uninstall.sh
```

Entfernt Container, Images, Modelle, Branding-Dateien und Desktop-Launcher. Optional auch Ollama, Docker und Chromium.

---

## Architektur

```
Browser/App
    ↓ HTTP localhost:3000
Open WebUI (Docker)
    ↓
    ├─→ Ollama (host) :11434 ─→ Qwen 2.5 14B (RTX 3060)
    ├─→ Whisper (im Container, CUDA) ─→ STT
    └─→ Piper TTS (Docker) :8000 ─→ deutsche Sprachausgabe
```

Alle Daten bleiben auf deinem PC. Kein Cloud-Service, kein Telemetrie, kein Account-Zwang.

---

## Lizenz

MIT — siehe [LICENSE](LICENSE).

**Genutzte Open-Source-Komponenten:**
- Open WebUI (MIT) — github.com/open-webui/open-webui
- Ollama (MIT) — github.com/ollama/ollama
- Qwen 2.5 (Apache 2.0) — huggingface.co/Qwen
- Whisper (MIT) — github.com/openai/whisper
- Piper TTS (MIT) — github.com/rhasspy/piper
- openedai-speech (AGPL) — github.com/matatonic/openedai-speech

> **Hinweis zum Branding-Patch:** Das `scripts/patch-webui.sh` entfernt den
> "(Open WebUI)" Suffix aus dem Fenstertitel. Für **private Nutzung** ist das
> ok; bei **kommerzieller Weiterverbreitung** prüf die aktuellen
> Open-WebUI-Lizenzbedingungen.

---

## Credits

Aufgebaut mit ❤️ von Maik. Die schwere Arbeit machen die Open-Source-Projekte oben — diese Installation klebt sie nur zu einer hübschen privaten KI zusammen.
