# kanji

A manga-panel login theme for SDDM. Ink on paper, sharp corners, and a
deliberately low blur so line art stays readable.

Written in QML for Qt6.

![preview](preview.png)

## Requirements

- SDDM built against Qt6
- `qt6-svg`, `qt6-declarative`, `qt6-imageformats`

```bash
sudo pacman -S --needed sddm qt6-svg qt6-declarative qt6-imageformats
```

## Install

```bash
git clone https://github.com/kubilaiswf/kanji-sddm
cd kanji-sddm
./install.sh
```

Manually:

```bash
sudo mkdir -p /usr/share/sddm/themes/kanji
sudo cp -rf Main.qml theme.conf metadata.desktop backgrounds /usr/share/sddm/themes/kanji/
sudo mkdir -p /etc/sddm.conf.d
printf '[Theme]\nCurrent=kanji\n' | sudo tee /etc/sddm.conf.d/10-theme.conf
```

## Using your own artwork

```bash
sudo cp your-art.png /usr/share/sddm/themes/kanji/backgrounds/wall.png
```

If the filename differs, update `background=` in `theme.conf`.

The theme reserves the left third of the screen for the panel, so images
whose subject sits toward the centre or right work best. Keep `blurAmount`
near zero for detailed line art; raise it for photographs, where the detail
would otherwise compete with the text.

## Configuration

Everything lives in `theme.conf`. No QML editing required.

| Key | Default | Purpose |
|---|---|---|
| `background` | `backgrounds/wall.png` | Path relative to the theme folder |
| `blurAmount` | `0.06` | `0` disables blur |
| `tintAmount` | `0.20` | Ink wash over the artwork |
| `paperColor` | `#e2d8bd` | Primary text and fills |
| `paperDimColor` | `#c7bb9b` | Labels and secondary text |
| `inkColor` | `#14120f` | Panel background, inverted text |
| `accentColor` | `#8f2b22` | Errors, power-button hover |
| `panelWidth` | `460` | Panel width in pixels |
| `fontFamily` | `JetBrainsMono Nerd Font` | Any installed family |
| `timeFormat` | `HH:mm` | Qt date-time format |
| `dateFormat` | `dddd · d MMMM yyyy` | Qt date-time format |
| `userLabel` | `USER` | Field label |
| `passwordLabel` | `PASSWORD` | Field label |
| `loginText` | `ENTER` | Button label |
| `errorMessage` | `ACCESS DENIED` | Shown on failed login |

### Picking a palette

Sample the colours from the artwork itself rather than dropping in a preset.
`paperColor` should be the lightest tone in the image, `inkColor` the
darkest. The theme reads as intentional when its palette and its background
come from the same source.

## Preview without logging out

```bash
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/kanji
```

Close the preview with your compositor's window-close shortcut — `Super+Q`
under Hyprland. It is a normal window, not a session.

## Troubleshooting

**The greeter falls back to the default theme.** Run the preview command and
read the QML error; the line number points into `Main.qml`.

**`Cannot assign to non-existent property`.** Something imported
`SddmComponents`, whose legacy controls shadow those from
`QtQuick.Controls`. This theme deliberately does not import it.

**Dropdown entries render blank.** Reading model roles through
`model[textRole]` inside a delegate returns `undefined` under
`delegateModel`. Declare the role as a required property instead — this
theme uses `required property string name`.

**Blank background.** Confirm `background=` points at a file that exists and
that `qt6-imageformats` is installed for PNG and WebP.

**Locked out of the greeter.** Switch to a TTY with `Ctrl+Alt+F2` and delete
`/etc/sddm.conf.d/10-theme.conf` to fall back to the default.

## Credits

The bundled wallpaper is a panel from *Naruto* by Masashi Kishimoto
(© Shueisha). It ships as a sample only and is not covered by this
repository's MIT license. Replace it with your own artwork.

## License

MIT — see [LICENSE](LICENSE).
