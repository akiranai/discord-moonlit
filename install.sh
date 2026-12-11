#!/usr/bin/env bash
# Puts the Moonlit theme into Vesktop (Discord). Run again after `git pull` to update.
#   ./install.sh                  fixed Lunaris colours
#   ./install.sh --follow-selene  colours follow Selene's palette (~/.config/selene/palette.css)
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
cfg="${XDG_CONFIG_HOME:-$HOME/.config}/vesktop"
[ -d "$cfg/themes" ] || { echo "Vesktop's theme folder was not found ($cfg/themes). Start Vesktop once, then run this again."; exit 1; }
follow=no; [ "${1:-}" = "--follow-selene" ] && follow=yes

# Keep a copy of the settings as they were, once.
bak="$cfg/settings/.moonlit-backup"
if [ ! -d "$bak" ] && ! compgen -G "$cfg/settings/.moonlit-backup-*" >/dev/null; then
  mkdir -p "$bak"; command cp -f "$cfg/settings/settings.json" "$bak/" 2>/dev/null || true
  command cp -f "$cfg/settings/quickCss.css" "$bak/" 2>/dev/null || true
  echo "Your earlier settings were copied to $bak"
fi

command cp -f "$here/dist/moonlit.theme.css" "$cfg/themes/moonlit.theme.css"
if [ "$follow" = yes ]; then
  pal="${XDG_CONFIG_HOME:-$HOME/.config}/selene/palette.css"
  [ -f "$pal" ] || { echo "Selene's colour file was not found ($pal)."; exit 1; }
  ln -sfn "$pal" "$cfg/themes/selene-palette.css"
else
  [ -L "$cfg/themes/selene-palette.css" ] && command rm -f "$cfg/themes/selene-palette.css"
fi

if pgrep -f '^/opt/vesktop/vesktop' >/dev/null || pgrep -x vesktop >/dev/null; then
  echo "Theme file installed. Vesktop is running, so switch it on yourself:"
  echo "  Settings -> Vencord -> Themes: tick Moonlit$([ "$follow" = yes ] && echo ' and selene-palette'), untick the others,"
  echo "  and turn off 'Enable Custom CSS' (the old quick CSS would repaint the colours)."
else
  python3 - "$cfg/settings/settings.json" "$follow" <<'PY'
import json, sys, os
path, follow = sys.argv[1], sys.argv[2] == "yes"
d = json.load(open(path))
d["enabledThemes"] = ["moonlit.theme.css"] + (["selene-palette.css"] if follow else [])
d["useQuickCss"] = False
tmp = path + ".tmp"
json.dump(d, open(tmp, "w"), indent=4)
os.replace(tmp, path)
PY
  echo "Moonlit is switched on. Start Vesktop to see it."
fi
