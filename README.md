# claude-speak

Sprachausgabe für Claude Code auf Ubuntu/GNOME. Liest die letzte Antwort
von Claude per Stop-Hook automatisch vor. Zwei Engines:

- **edge** (Default): Microsofts neuronale Stimmen via [edge-tts](https://github.com/rany2/edge-tts),
  online, kostenlos, sehr natürlich. Der Text wird an Microsoft geschickt.
- **piper**: [Piper-TTS](https://github.com/rhasspy/piper), komplett lokal. Wird automatisch
  als Fallback genutzt, wenn Edge keine Antwort liefert (kein Netz).

Stoppen mit Hotkey (Standard: `Ctrl+Shift+X`).

Gegenstück zu [whisper-dictate](https://github.com/d-gstrein/whisper-dictate) —
zusammen: per Push-to-Talk diktieren, Antwort wird vorgelesen.

## Voraussetzungen

- Ubuntu / GNOME (Wayland oder X11)
- Python 3.10+
- PulseAudio bzw. PipeWire mit `paplay`
- `ffplay` (Paket `ffmpeg`) für die Edge-Wiedergabe
- Claude Code installiert (für den Stop-Hook)

## Installation

```bash
git clone git@github.com:d-gstrein/claude-speak.git ~/Projekte/claude-speak
cd ~/Projekte/claude-speak
./install.sh
```

Das Script:
- legt `venv/` an und installiert `edge-tts` und `piper-tts`
- lädt die deutsche Stimme `de_DE-kerstin-low` (weiblich, ~61 MB) nach `voices/`
- symlinkt `speak` als `~/.local/bin/claude-speak`
- trägt einen `Stop`-Hook in `~/.claude/settings.json` ein
- registriert `Ctrl+Shift+X` als GNOME-Hotkey für Stop

## Nutzung

- **Automatisch:** Sobald Claude Code mit einer Antwort fertig ist, liest Piper sie vor.
- **Stoppen:** `Ctrl+Shift+X` oder `claude-speak --stop`.
- **Manuell vorlesen:** `echo "Text" | claude-speak`
- **Andere Stimme testen:** `echo "Text" | claude-speak --voice de-AT-IngridNeural` (Edge) oder `--voice de_DE-ramona-low` (Piper)
- **Engine erzwingen:** `claude-speak --engine piper`
- **Stimmen auflisten:** `claude-speak --list-voices`
- **Ganze Antwort statt nur erstem Satz:** `... | claude-speak --full`

## Konfiguration

Datei `~/.config/claude-speak/config` (Vorlage: `config.example`), wird vom
Script gelesen. Umgebungsvariablen haben Vorrang vor der Datei:

- `CLAUDE_SPEAK_ENGINE` — `edge` oder `piper` (Default `edge`)
- `CLAUDE_SPEAK_EDGE_VOICE` — Edge-Stimme (Default `de-DE-KatjaNeural`), Liste: `claude-speak --list-voices`
- `CLAUDE_SPEAK_EDGE_RATE` / `CLAUDE_SPEAK_EDGE_PITCH` — Edge-Tempo (`+10%`) und Tonhöhe (`-20Hz`)
- `CLAUDE_SPEAK_VOICE` — Piper-Stimme: Name in `voices/` oder Pfad zur `.onnx` (Default `de_DE-kerstin-low`)
- `CLAUDE_SPEAK_SPEAKER` — Speaker-ID bei Multi-Speaker-Modellen (z. B. `de_DE-mls-medium`)
- `CLAUDE_SPEAK_LENGTH_SCALE` — Tempo (1.0 normal, kleiner = schneller)
- `CLAUDE_SPEAK_SENTENCE_SILENCE` — Pause zwischen Sätzen in Sekunden
- `CLAUDE_SPEAK_VOLUME` — Lautstärke-Faktor
- `CLAUDE_SPEAK_MIN_CHARS` — kürzere Antworten werden nicht vorgelesen
- `CLAUDE_SPEAK_TRUNCATE_CHARS` — längere Antworten: nur erster Satz (0 = alles)

Die Samplerate wird aus der `.onnx.json` der Stimme gelesen (low = 16 kHz, medium/high = 22 kHz).

Weitere Stimmen: <https://huggingface.co/rhasspy/piper-voices>. Deutsch, weiblich:
`de_DE-kerstin-low`, `de_DE-ramona-low`, `de_DE-eva_k-x_low`. Männlich:
`de_DE-thorsten-medium`, `de_DE-thorsten-high`. Herunterladen mit
`CLAUDE_SPEAK_VOICE_NAME=… CLAUDE_SPEAK_VOICE_PATH=de/de_DE/… ./install.sh`
oder direkt per `wget` nach `voices/` (`.onnx` und `.onnx.json`).

## Deinstallation

```bash
./uninstall.sh
```
