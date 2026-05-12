# claude-speak

Lokale Sprachausgabe für Claude Code auf Ubuntu/GNOME. Liest die letzte Antwort
von Claude per Stop-Hook automatisch vor, via [Piper-TTS](https://github.com/rhasspy/piper).
Stoppen mit Hotkey (Standard: `Ctrl+Shift+X`).

Gegenstück zu [whisper-dictate](https://github.com/d-gstrein/whisper-dictate) —
zusammen: per Push-to-Talk diktieren, Antwort wird vorgelesen.

## Voraussetzungen

- Ubuntu / GNOME (Wayland oder X11)
- Python 3.10+
- PulseAudio bzw. PipeWire mit `paplay`
- Claude Code installiert (für den Stop-Hook)

## Installation

```bash
git clone git@github.com:d-gstrein/claude-speak.git ~/Projekte/claude-speak
cd ~/Projekte/claude-speak
./install.sh
```

Das Script:
- legt `venv/` an und installiert `piper-tts`
- lädt die deutsche Stimme `de_DE-thorsten-medium` (~61 MB) nach `voices/`
- symlinkt `speak` als `~/.local/bin/claude-speak`
- trägt einen `Stop`-Hook in `~/.claude/settings.json` ein
- registriert `Ctrl+Shift+X` als GNOME-Hotkey für Stop

## Nutzung

- **Automatisch:** Sobald Claude Code mit einer Antwort fertig ist, liest Piper sie vor.
- **Stoppen:** `Ctrl+Shift+X` oder `claude-speak --stop`.
- **Manuell vorlesen:** `echo "Text" | claude-speak`

## Konfiguration

Umgebungsvariablen:

- `CLAUDE_SPEAK_VOICE` — Pfad zu einer anderen `.onnx`-Stimme

Andere Stimmen findest du unter <https://huggingface.co/rhasspy/piper-voices>.
Weitere deutsche Optionen: `de_DE-thorsten-high` (besser, langsamer),
`de_DE-kerstin-low`, `de_DE-eva_k-x_low`.

## Deinstallation

```bash
./uninstall.sh
```
