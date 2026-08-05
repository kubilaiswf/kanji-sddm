# kanji

A manga-panel login theme for SDDM. Ink on paper, sharp corners, and a
deliberately low blur so line art stays readable.

Written in QML for Qt6.

![preview](screenshots/preview.png)

## Requirements

- SDDM built against Qt6
- `qt6-svg`, `qt6-declarative`, `qt6-imageformats`
- `imagemagick` — optional, only for palette extraction
- `grim` — optional, only for screenshots

```bash
sudo pacman -S --needed sddm qt6-svg qt6-declarative qt6-imageformats imagemagick grim
```

## Install

```bash
git clone https://github.com/kubilaiswf/kanji-sddm
cd kanji-sddm
chmod +x install.sh palette.sh preview.sh
./install.sh
```

The installer asks three questions: which wallpaper to use, where the panel
should sit, and whether to derive the palette from that image. Palette
extraction defaults to yes, since a theme whose colours come from its own
background reads as deliberate rather than applied. Press Enter through all
three to install the theme exactly as shipped.

If you would rather not run a script:

```bash
sudo mkdir -p /usr/share/sddm/themes/kanji
sudo cp -rf Main.qml theme.conf metadata.desktop backgrounds screenshots \
    /usr/share/sddm/themes/kanji/
sudo mkdir -p /etc/sddm.conf.d
printf '[Theme]\nCurrent=kanji\n' | sudo tee /etc/sddm.conf.d/10-theme.conf
```

## Panel position

The panel occupies roughly a third of the screen and the backdrop gradient
follows it, mirroring itself for `right` and fading in from both edges for
`center`. This makes the position a compositional decision rather than a
preference: it should be chosen against the artwork.

| | | |
|---|---|---|
| ![center](screenshots/shot-center.png) <br> `center` — symmetric artwork | ![right](screenshots/shot-right.png) <br> `right` — subject sits left | ![palette](screenshots/shot-jedx95.png) <br> palette derived from the image |

| Value | Use when |
|---|---|
| `left` | The subject sits right of centre |
| `center` | The artwork is symmetric, or busy edge to edge |
| `right` | The subject sits left of centre |

```ini
panelPosition=left
panelMargin=88
```

## Preview and iterate

```bash
./preview.sh
```

The greeter opens as an ordinary window; close it with your compositor's
close shortcut (`Super+Q` under Hyprland). It is a preview, not a session —
logging in from it does nothing.

`preview.sh` also drives the whole compare-and-adjust loop, so you can try a
wallpaper, a position and a palette in one command:

```bash
./preview.sh -w ~/Wallpapers/art.png -p center -c -s shot.png
```

| Flag | Effect |
|---|---|
| `-w PATH` | Copy a new wallpaper in and point `theme.conf` at it |
| `-p POS` | Set panel position: `left`, `center` or `right` |
| `-c` | Derive the palette from the current wallpaper |
| `-s [FILE]` | Capture a screenshot (default `preview.png`) |
| `-d N` | Screenshot delay in seconds (default 4) |

The screenshot has to be scheduled *before* the greeter opens, since the
greeter takes over the screen — that is what the delay is for. `grim` is
used when present, falling back to `spectacle`, `scrot` or `maim`.

## Bundled wallpapers

`backgrounds/` ships with several images so the theme looks finished on
first run. Switch between them by editing `background=` in `theme.conf`, or
by passing `-w` to `preview.sh`. Each was picked for a different panel
position; see [Credits](#credits) for their sources.

## Deriving a palette from the wallpaper

```bash
./palette.sh backgrounds/art.png                      # print only
./palette.sh backgrounds/art.png --write theme.conf   # apply
```

Dominant-colour extraction on its own produces unusable results: a dark
image yields a dark "lightest" colour and the text stops being legible.
`palette.sh` therefore clamps luminance after sampling — `paperColor` is
forced above 0.80 and `inkColor` below 0.09 on the Rec.709 scale, scaling
all three channels by the same factor so the hue survives.

A dark sepia such as `#3a3428` (luminance 0.21) comes out as `#e1ca9b`:
still sepia, now readable.

The accent is the most saturated colour in the mid-luminance band, which
keeps it legible against both the paper and the ink. When no candidate
qualifies it falls back to the default red.

**`--write` overwrites the colour lines in `theme.conf`.** Keep a copy if
you have hand-tuned them.

## Configuration

Everything lives in `theme.conf`. No QML editing required.

| Key | Default | Purpose |
|---|---|---|
| `background` | `backgrounds/itachi.png` | Path relative to the theme folder |
| `blurAmount` | `0.06` | `0` disables blur |
| `tintAmount` | `0.20` | Ink wash over the artwork |
| `paperColor` | `#e2d8bd` | Primary text and fills |
| `paperDimColor` | `#c7bb9b` | Labels and secondary text |
| `inkColor` | `#14120f` | Panel background, inverted text |
| `inkSoftColor` | `#26221b` | Reserved for future surfaces |
| `accentColor` | `#8f2b22` | Errors, power-button hover |
| `panelWidth` | `460` | Panel width in pixels |
| `panelPosition` | `left` | `left`, `center` or `right` |
| `panelMargin` | `88` | Distance from the screen edge |
| `fontFamily` | `JetBrainsMono Nerd Font` | Any installed family |
| `timeFormat` | `HH:mm` | Qt date-time format |
| `dateFormat` | `dddd · d MMMM yyyy` | Qt date-time format |
| `userLabel` | `USER` | Field label |
| `passwordLabel` | `PASSWORD` | Field label |
| `loginText` | `ENTER` | Button label |
| `errorMessage` | `ACCESS DENIED` | Shown on failed login |

Keep `blurAmount` near zero for detailed line art; raise it for photographs,
where fine detail would otherwise compete with the text.

## Credits

The bundled wallpapers are included as samples so the theme looks complete
on first run. They are **not** covered by this repository's MIT license —
each remains the property of its creator.

| File | Source |
|---|---|
| `itachi.png` | Panel from *Naruto* by Masashi Kishimoto (© Shueisha) |
| `wallhaven-jedx95.png` | wallhaven.cc |
| `wallhaven-wqm2e6.png` | wallhaven.cc |

## License

MIT — see [LICENSE](LICENSE). Applies to the QML, the scripts and the
documentation; not to the bundled artwork.
