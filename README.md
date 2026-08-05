# kanji

A manga-panel login theme for SDDM. Ink on paper, sharp corners, low blur so
line art stays readable. QML / Qt6.

![preview](screenshots/preview.png)

## Install

```bash
git clone https://github.com/kubilaiswf/kanji-sddm
cd kanji-sddm
chmod +x install.sh palette.sh preview.sh
./install.sh
```

The installer asks for a wallpaper, a panel position, and whether to derive
the palette from that image. Press Enter through all three to install as
shipped.

Dependencies: `sddm qt6-svg qt6-declarative qt6-imageformats`, plus
`imagemagick` for palette extraction and `grim` for screenshots.

## Panel position

The panel takes about a third of the screen and the backdrop gradient
follows it, so pick the side against the artwork rather than by preference.

| | |
|---|---|
| ![left](screenshots/shot-itachi.png) <br> `left` — subject sits right | ![center](screenshots/shot-center.png) <br> `center` — symmetric artwork |
| ![right](screenshots/shot-right.png) <br> `right` — subject sits left | ![palette](screenshots/shot-jedx95.png) <br> palette derived from the image |

## Preview and iterate

```bash
./preview.sh                                          # just look
./preview.sh -w ~/art.png -p center -c -s shot.png    # swap, recolour, capture
```

`-w` wallpaper · `-p` position · `-c` derive palette · `-s` screenshot ·
`-d` delay (default 4s)

The greeter opens as an ordinary window — close it with your compositor's
close shortcut. Screenshots are scheduled before it opens, hence the delay.

## Configuration

All in `theme.conf`; no QML editing.

| Key | Default | Purpose |
|---|---|---|
| `background` | `backgrounds/itachi.png` | Path relative to the theme folder |
| `blurAmount` | `0.06` | `0` disables blur. Keep low for line art |
| `tintAmount` | `0.20` | Ink wash over the artwork |
| `paperColor` | `#e2d8bd` | Primary text and fills |
| `paperDimColor` | `#c7bb9b` | Labels, secondary text |
| `inkColor` | `#14120f` | Panel background, inverted text |
| `accentColor` | `#8f2b22` | Errors, power-button hover |
| `panelWidth` | `460` | Panel width in px |
| `panelPosition` | `left` | `left`, `center`, `right` |
| `panelMargin` | `88` | Distance from the screen edge |
| `fontFamily` | `JetBrainsMono Nerd Font` | Any installed family |
| `timeFormat` | `HH:mm` | Qt date-time format |
| `dateFormat` | `dddd · d MMMM yyyy` | Qt date-time format |
| `userLabel` `passwordLabel` `loginText` `errorMessage` | | Interface strings |

Colours can be regenerated at any time:

```bash
./palette.sh backgrounds/art.png --write theme.conf
```

Sampling alone gives unreadable results on dark images, so luminance is
clamped afterwards — paper above 0.80, ink below 0.09 on Rec.709 — scaling
all channels equally so the hue survives.

## Troubleshooting

**Greeter falls back to the default theme.** Run `./preview.sh` and read the
QML error; the line number points into `Main.qml`.

**`Cannot assign to non-existent property`.** Something imported
`SddmComponents`, whose legacy controls shadow `QtQuick.Controls`.

**Dropdown entries render blank.** `model[textRole]` returns `undefined`
inside a `delegateModel` delegate, and overriding `contentItem` on
`ItemDelegate` hides the text. Declare roles as required properties and use
plain `Item` delegates, as this theme does.

**Locked out.** `Ctrl+Alt+F2`, then delete `/etc/sddm.conf.d/10-theme.conf`.

## Credits

Bundled wallpapers are samples, **not** covered by the MIT license — each
remains its creator's property.

| File | Source |
|---|---|
| `itachi.png` | *Naruto* by Masashi Kishimoto (© Shueisha) |
| `wallhaven-jedx95.png` `wallhaven-wqm2e6.png` | wallhaven.cc |

## License

MIT — applies to the QML, scripts and documentation, not the artwork.
