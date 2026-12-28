#!/usr/bin/env bash
# Takes Moonlit out of Vesktop and puts the earlier theme choice back. Close Vesktop first.
set -euo pipefail
cfg="${XDG_CONFIG_HOME:-$HOME/.config}/vesktop"
if pgrep -f '^/opt/vesktop/vesktop' >/dev/null || pgrep -x vesktop >/dev/null; then
  echo "Close Vesktop first (tray icon -> Quit), then run this again."; exit 1
fi
bak="$(command ls -d "$cfg"/settings/.moonlit-backup* 2>/dev/null | head -1 || true)"
if [ -n "$bak" ] && [ -f "$bak/settings.json" ]; then
  python3 - "$cfg/settings/settings.json" "$bak/settings.json" <<'PY'
import json, sys, os
path, old = sys.argv[1], json.load(open(sys.argv[2]))
d = json.load(open(path))
d["enabledThemes"] = old.get("enabledThemes", [])
d["useQuickCss"] = old.get("useQuickCss", False)
tmp = path + ".tmp"
json.dump(d, open(tmp, "w"), indent=4)
os.replace(tmp, path)
PY
  if [ -f "$bak/vesktop-settings.json" ] && [ -f "$cfg/settings.json" ]; then
    python3 - "$cfg/settings.json" "$bak/vesktop-settings.json" <<'PY'
import json, sys, os
path, old = sys.argv[1], json.load(open(sys.argv[2]))
d = json.load(open(path))
for k in ("customTitleBar", "transparencyOption"):
    if k in old: d[k] = old[k]
    else: d.pop(k, None)
tmp = path + ".tmp"
json.dump(d, open(tmp, "w"), indent=4)
os.replace(tmp, path)
PY
  fi
  echo "Your earlier theme choice is back (from $bak)."
else
  echo "No backup found; pick a theme yourself in Settings -> Vencord -> Themes."
fi
command rm -f "$cfg/themes/moonlit.theme.css"
for f in petals.avif dust.avif; do [ -f "$cfg/themes/moonlit/$f" ] && command rm -f "$cfg/themes/moonlit/$f"; done
[ -d "$cfg/themes/moonlit" ] && rmdir --ignore-fail-on-non-empty "$cfg/themes/moonlit"
for f in selene-palette.css selene-night.css; do [ -L "$cfg/themes/$f" ] && command rm -f "$cfg/themes/$f"; done
echo "Moonlit removed. Start Vesktop."
