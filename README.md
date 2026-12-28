# Moonlit for Discord

A dark theme for Discord in night blue, gold and ivory: the whole window is one pane of dark glass, your desktop comes through it blurred, and petals drift by behind it. Now and then one lands on the pane, rests there and slides off.

![Discord with the Moonlit theme; all text is hidden](docs/screenshot.png)

Discord with the theme on. All names and text in the picture are replaced by dots for privacy.

## What you need

- **Vesktop** (a Discord client with Vencord built in). Plain Discord cannot load themes.
- Linux. The install script looks for Vesktop's settings in `~/.config/vesktop` and uses `bash` and `python3`. I tried it on one Linux setup only; it is untested elsewhere.
- Internet when Discord starts. The layout (rounded panels) and Discord's colour names come from the **Midnight** theme by refact0r (MIT licence), which this theme loads from `refact0r.github.io`. Without internet you get the glass on Discord's normal layout.
- A desktop that blurs what lies behind see-through windows (Hyprland, KDE and others do). Without one the window is simply dark; `./install.sh --solid` keeps it closed altogether.
- Optional: the fonts Manrope and Cormorant installed on your system (both free, SIL Open Font License). Without them Discord's own font is used.

## Install

```bash
git clone https://github.com/akiranai/discord-moonlit
cd discord-moonlit
./install.sh
```

If Vesktop is closed, the script switches the theme on for you. If Vesktop is running, it only copies the file; then tick **Moonlit** in Settings > Vencord > Themes and turn off "Enable Custom CSS".

For the glass it also switches on Vesktop's own title bar and transparency (Settings > Vesktop); if Vesktop is running, do that yourself and restart it.

Before changing anything the script copies your current Vesktop settings to `~/.config/vesktop/settings/.moonlit-backup/`.

To update: `git pull`, then `./install.sh` again.

## Remove

Quick: untick **Moonlit** in Settings > Vencord > Themes.

Complete: close Vesktop, then run `./uninstall.sh`. It deletes the theme file and restores your earlier theme choice from the backup.

## Known limits

- The petals move only while Discord is the window in front; with Discord's "Reduced motion" setting on there are none. They cost about 3 % of one processor core while moving.
- On Hyprland give the window the rule `xray = true`: the glass then shows the blurred wallpaper only, and words stay easy to read when a white window lies behind it.
- Discord updates can rename parts of its page. Then one area may show Discord's grey, or the petals are missing. Restart Discord first; if that does not help, untick the theme and open an issue.
- Optional: if you use the Selene desktop shell (https://github.com/akiranai/Selene), `./install.sh --follow-selene` makes the colours follow its palette file `~/.config/selene/palette.css`, those of the petals too.

## What is in here

- `src/moonlit.css`: the theme, written by hand.
- `dist/moonlit.theme.css`: the file Discord loads (the same, with the pictures inside). Made by `node tools/build.mjs`.
- `theme/petals/`: the pictures of the petals.
- `tools/`: the build script and a helper for inspecting the running Discord window.

## Licence

MIT, see `LICENSE`.
