#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
cd "$SCRIPT_DIR"

VOICE_NAME="${CLAUDE_SPEAK_VOICE_NAME:-de_DE-kerstin-low}"
VOICE_BASE="https://huggingface.co/rhasspy/piper-voices/resolve/main"
VOICE_PATH="${CLAUDE_SPEAK_VOICE_PATH:-de/de_DE/kerstin/low}"

for tool in paplay ffplay; do
    command -v "$tool" >/dev/null || echo "WARNUNG: $tool fehlt (paplay: pulseaudio-utils, ffplay: ffmpeg)"
done

echo "==> Setup venv"
python3 -m venv venv
./venv/bin/pip install --upgrade pip
./venv/bin/pip install -r requirements.txt

echo "==> Stimme herunterladen ($VOICE_NAME)"
mkdir -p voices
if [[ ! -f "voices/${VOICE_NAME}.onnx" ]]; then
    wget -q --show-progress "${VOICE_BASE}/${VOICE_PATH}/${VOICE_NAME}.onnx" -O "voices/${VOICE_NAME}.onnx"
fi
if [[ ! -f "voices/${VOICE_NAME}.onnx.json" ]]; then
    wget -q "${VOICE_BASE}/${VOICE_PATH}/${VOICE_NAME}.onnx.json" -O "voices/${VOICE_NAME}.onnx.json"
fi

echo "==> Symlink in ~/.local/bin"
mkdir -p "$HOME/.local/bin"
ln -sf "$SCRIPT_DIR/speak" "$HOME/.local/bin/claude-speak"

echo "==> Claude-Code Stop-Hook eintragen"
SETTINGS="$HOME/.claude/settings.json"
if [[ -f "$SETTINGS" ]]; then
    python3 - "$SETTINGS" "$SCRIPT_DIR/claude-stop-hook" <<'PYEOF'
import json, sys
path, hook_cmd = sys.argv[1], sys.argv[2]
with open(path) as f:
    cfg = json.load(f)
hooks = cfg.setdefault("hooks", {})
stop = hooks.setdefault("Stop", [])
for group in stop:
    for h in group.get("hooks", []):
        if h.get("command") == hook_cmd:
            print("Hook bereits eingetragen.")
            sys.exit(0)
stop.append({"matcher": "", "hooks": [{"type": "command", "command": hook_cmd}]})
with open(path, "w") as f:
    json.dump(cfg, f, indent=2, ensure_ascii=False)
print("Hook eingetragen.")
PYEOF
else
    echo "  ~/.claude/settings.json existiert nicht — bitte manuell anlegen."
fi

echo "==> GNOME-Hotkey Ctrl+Shift+X für Stop einrichten"
KB_PATH="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/claude-speak-stop/"
OLD=$(gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings)
NEW=$(python3 -c "import sys,ast; l=ast.literal_eval('$OLD'.strip()); p='$KB_PATH'; print(l if p in l else l+[p])")
gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "$NEW"
SCHEMA="org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:$KB_PATH"
gsettings set $SCHEMA name 'Claude Speak Stop'
gsettings set $SCHEMA command "$HOME/.local/bin/claude-speak --stop"
gsettings set $SCHEMA binding '<Ctrl><Shift>x'

echo
echo "Fertig. Test: echo 'Hallo Welt' | $HOME/.local/bin/claude-speak"
echo "Stop:  Ctrl+Shift+X  oder  claude-speak --stop"
