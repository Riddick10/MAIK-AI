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

## Schnellstart

```bash
git clone https://github.com/<dein-user>/maik-ai.git
cd maik-ai
chmod +x install.sh
./install.sh
```

Das Skript installiert automatisch:
1. Docker + NVIDIA Container Toolkit
2. Ollama + Sprachmodelle (~13 GB Download)
3. Open WebUI im Docker-Container
4. Piper TTS Server + deutsche Stimmen (~500 MB)
5. Chromium für die App-Optik
6. Desktop-Launcher mit MAIK AI Logo

**Dauer:** ~20–30 Min je nach Internetgeschwindigkeit.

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
