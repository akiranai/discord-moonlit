# Moonlit for Discord

Discord as one pane of dark glass, with petals in the wind behind the words.

![A chat on dark glass; petals gather into a whirl behind the words](docs/petals.webp)

<sub>A test page with invented messages, wearing the theme.</sub>

## Install

Needs **Vesktop** on Linux; plain Discord cannot load themes.

```bash
git clone https://github.com/akiranai/discord-moonlit
cd discord-moonlit
./install.sh
```

If Vesktop was open, tick **Moonlit** in Settings > Vencord > Themes and turn off "Enable Custom CSS".

**Update:** `git pull`, then `./install.sh` again.<br>
**Remove:** close Vesktop, then `./uninstall.sh`.

The glass needs a desktop that blurs see-through windows, such as Hyprland. The petals rest while another
window is in front, and with Discord's "Reduced motion".

## More

[What the script changes, limits and what is inside](docs/DETAILS.md) · made to go with
[Selene](https://github.com/akiranai/Selene) · [MIT](LICENSE)
