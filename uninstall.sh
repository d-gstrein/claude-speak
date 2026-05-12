#!/usr/bin/env bash
set -euo pipefail

echo "==> Symlink entfernen"
rm -f "$HOME/.local/bin/claude-speak"

echo "==> Stop-Hook aus ~/.claude/settings.json entfernen"
SETTINGS="$HOME/.claude/settings.json"
if [[ -f "$SETTINGS" ]]; then
    python3 - "$SETTINGS" <<'PYEOF'
import json, sys
path = sys.argv[1]
with open(path) as f:
    cfg = json.load(f)
stop = cfg.get("hooks", {}).get("Stop", [])
new = []
for group in stop:
    inner = [h for h in group.get("hooks", []) if "claude-speak" not in h.get("command", "") and "claude-stop-hook" not in h.get("command", "")]
    if inner:
        group["hooks"] = inner
        new.append(group)
if new:
    cfg["hooks"]["Stop"] = new
elif "hooks" in cfg:
    cfg["hooks"].pop("Stop", None)
    if not cfg["hooks"]:
        cfg.pop("hooks")
with open(path, "w") as f:
    json.dump(cfg, f, indent=2, ensure_ascii=False)
PYEOF
fi

echo "==> GNOME-Hotkey entfernen"
KB_PATH="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/claude-speak-stop/"
OLD=$(gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings)
NEW=$(python3 -c "import sys,ast; l=ast.literal_eval('$OLD'.strip()); p='$KB_PATH'; print([x for x in l if x != p])")
gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "$NEW"

echo "Fertig. Projektverzeichnis $HOME/Projekte/claude-speak kannst du manuell löschen."
