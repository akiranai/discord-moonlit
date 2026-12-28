#!/usr/bin/env bash
# Puts the Moonlit theme into Vesktop (Discord). Run again after `git pull` to update.
#   ./install.sh                  fixed Lunaris colours
#   ./install.sh --follow-selene  colours follow Selene's palette (~/.config/selene/palette.css)
#   ./install.sh --solid          no glass: the window stays closed and dark (can stand beside the other one)
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
cfg="${XDG_CONFIG_HOME:-$HOME/.config}/vesktop"
[ -d "$cfg/themes" ] || { echo "Vesktop's theme folder was not found ($cfg/themes). Start Vesktop once, then run this again."; exit 1; }
follow=no; solid=no
for a in "$@"; do case "$a" in --follow-selene) follow=yes;; --solid) solid=yes;; *) echo "Unknown option: $a"; exit 1;; esac; done

# Keep a copy of the settings as they were, once.
bak="$cfg/settings/.moonlit-backup"
if [ ! -d "$bak" ] && ! compgen -G "$cfg/settings/.moonlit-backup-*" >/dev/null; then
  mkdir -p "$bak"; command cp -f "$cfg/settings/settings.json" "$bak/" 2>/dev/null || true
  command cp -f "$cfg/settings/quickCss.css" "$bak/" 2>/dev/null || true
  command cp -f "$cfg/settings.json" "$bak/vesktop-settings.json" 2>/dev/null || true
  echo "Your earlier settings were copied to $bak"
fi

# The films first: Vesktop loads a theme anew as soon as its file changes.
mkdir -p "$cfg/themes/moonlit"
command cp -f "$here"/dist/moonlit/*.avif "$cfg/themes/moonlit/"
command cp -f "$here/dist/moonlit.theme.css" "$cfg/themes/moonlit.theme.css"
[ "$solid" = yes ] && printf '\n:root { --ml-solid: var(--selene-night-top, #05071c); }\n' >> "$cfg/themes/moonlit.theme.css"
if [ "$follow" = yes ]; then
  pal="${XDG_CONFIG_HOME:-$HOME/.config}/selene/palette.css"
  [ -f "$pal" ] || { echo "Selene's colour file was not found ($pal)."; exit 1; }
  ln -sfn "$pal" "$cfg/themes/selene-palette.css"
else
  [ -L "$cfg/themes/selene-palette.css" ] && command rm -f "$cfg/themes/selene-palette.css"
fi
# Pictures of an earlier version of this theme; it needs none any more.
[ -L "$cfg/themes/selene-night.css" ] && command rm -f "$cfg/themes/selene-night.css"

if pgrep -f '^/opt/vesktop/vesktop' >/dev/null || pgrep -x vesktop >/dev/null; then
  echo "Theme file installed. Vesktop is running, so switch it on yourself:"
  echo "  Settings -> Vencord -> Themes: tick Moonlit$([ "$follow" = yes ] && echo ', selene-palette'), untick the others,"
  echo "  and turn off 'Enable Custom CSS' (the old quick CSS would repaint the colours)."
  [ "$solid" = yes ] || echo "  For the glass: Settings -> Vesktop: Discord Titlebar on, Transparency not None, then restart Vesktop."
else
  python3 - "$cfg/settings/settings.json" "$cfg/settings.json" "$follow" "$solid" <<'PY'
import json, sys, os
def save(path, d):
    tmp = path + ".tmp"
    json.dump(d, open(tmp, "w"), indent=4)
    os.replace(tmp, path)
vencord, vesktop, follow, solid = sys.argv[1], sys.argv[2], sys.argv[3] == "yes", sys.argv[4] == "yes"
d = json.load(open(vencord))
d["enabledThemes"] = ["moonlit.theme.css"] + (["selene-palette.css"] if follow else [])
d["useQuickCss"] = False
save(vencord, d)
# The window lets the desktop through only with both of these.
if not solid:
    d = json.load(open(vesktop)) if os.path.exists(vesktop) else {}
    d["customTitleBar"] = True
    if d.get("transparencyOption", "none") == "none": d["transparencyOption"] = "acrylic"
    save(vesktop, d)
PY
  echo "Moonlit is switched on. Start Vesktop to see it."
fi
