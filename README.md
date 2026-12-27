# Moonlit for Discord

A dark theme for Discord in night blue, gold and ivory, with a painted lake at night behind everything: a crescent moon behind a blossom branch, far hills and water lilies, drifting cloud and northern light, the moon's path on the water, twinkling stars, a falling petal and an occasional shooting star.

![Discord with the Moonlit theme; all text is hidden](docs/screenshot.png)

Discord with the theme on. All names and text in the picture are replaced by dots for privacy.

## What you need

- **Vesktop** (a Discord client with Vencord built in). Plain Discord cannot load themes.
- Linux. The install script looks for Vesktop's settings in `~/.config/vesktop` and uses `bash` and `python3`. I tried it on one Linux setup only; it is untested elsewhere.
- Internet when Discord starts. The layout (rounded panels) and Discord's colour names come from the **Midnight** theme by refact0r (MIT licence), which this theme loads from `refact0r.github.io`. Without internet you get the night on Discord's normal layout.
- Optional: the fonts Manrope and Cormorant installed on your system (both free, SIL Open Font License). Without them Discord's own font is used.

## Install

```bash
git clone https://github.com/akiranai/discord-moonlit
cd discord-moonlit
./install.sh
```

If Vesktop is closed, the script switches the theme on for you. If Vesktop is running, it only copies the file; then tick **Moonlit** in Settings > Vencord > Themes and turn off "Enable Custom CSS".

Before changing anything the script copies your current Vesktop settings to `~/.config/vesktop/settings/.moonlit-backup/`.

To update: `git pull`, then `./install.sh` again.

## Remove

Quick: untick **Moonlit** in Settings > Vencord > Themes.

Complete: close Vesktop, then run `./uninstall.sh`. It deletes the theme file and restores your earlier theme choice from the backup.

## Known limits

- The picture moves only while Discord is the window in front, and not at all if Discord's "Reduced motion" setting is on. It costs a few percent of one processor core while moving.
- Discord updates can rename parts of its page. Then one area may show Discord's grey, or part of the picture is missing or stops moving. Restart Discord first; if that does not help, untick the theme and open an issue.
- The scene is made of prepared pictures animated with plain CSS, because a theme cannot run scripts.
- Optional: if you use the Selene desktop shell (https://github.com/akiranai/Selene), `./install.sh --follow-selene` makes the colours follow its palette file `~/.config/selene/palette.css`, and the pictures too if Selene keeps them in `~/.config/selene/night/`.

## What is in here

- `src/moonlit.css`: the theme, written by hand.
- `dist/moonlit.theme.css`: the file Discord loads (the same, with the pictures inside). Made by `node tools/build.mjs`.
- `theme/night/`: the painted pictures of the scene.
- `theme/sky/`: the drawn star layers. Made by `node tools/bake-sky.mjs theme/sky` (needs `chromium`).
- `tools/`: the build and star drawing scripts and a helper for inspecting the running Discord window.

## Licence

MIT, see `LICENSE`.
