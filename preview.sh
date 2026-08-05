#!/usr/bin/env bash
# preview.sh — launch the greeter and optionally capture a screenshot.
#
# The greeter takes over the screen, so a screenshot has to be scheduled
# before it opens. This backgrounds a delayed capture, then starts the
# greeter in the foreground.
#
# usage:
#   ./preview.sh                       just preview
#   ./preview.sh -s                    capture to preview.png after 4s
#   ./preview.sh -s shot.png -d 6      custom file and delay
#   ./preview.sh -w ~/Wallpapers/x.png -p center -c
#       swap wallpaper, set position, derive colours, then preview

set -e

THEME_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SHOT=""
OUT="preview.png"
DELAY=4
WALL=""
POS=""
COLORS=0

while [ $# -gt 0 ]; do
    case "$1" in
        -s|--shot)
            SHOT=1
            case "$2" in
                ""|-*) ;;
                *) OUT="$2"; shift ;;
            esac
            ;;
        -d|--delay)    DELAY="$2"; shift ;;
        -w|--wallpaper) WALL="$2"; shift ;;
        -p|--position) POS="$2"; shift ;;
        -c|--colors)   COLORS=1 ;;
        -h|--help)
            sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'
            exit 0
            ;;
        *) echo "unknown option: $1" >&2; exit 1 ;;
    esac
    shift
done

cd "$THEME_DIR"

# ---------------------------------------------------------- wallpaper ----
if [ -n "$WALL" ]; then
    if [ ! -f "$WALL" ]; then
        echo "error: $WALL not found" >&2
        exit 1
    fi
    mkdir -p backgrounds
    EXT="${WALL##*.}"
    cp -f "$WALL" "backgrounds/wall.$EXT"
    sed -i "s|^background=.*|background=backgrounds/wall.$EXT|" theme.conf
    echo ":: wallpaper -> backgrounds/wall.$EXT"
fi

# ----------------------------------------------------------- position ----
if [ -n "$POS" ]; then
    case "$POS" in
        left|center|right)
            sed -i "s|^panelPosition=.*|panelPosition=$POS|" theme.conf
            grep -q '^panelPosition=' theme.conf || echo "panelPosition=$POS" >> theme.conf
            echo ":: position -> $POS"
            ;;
        *) echo "error: position must be left, center or right" >&2; exit 1 ;;
    esac
fi

# ------------------------------------------------------------ palette ----
if [ "$COLORS" = "1" ]; then
    CURRENT=$(grep '^background=' theme.conf | cut -d= -f2)
    if [ -x ./palette.sh ] && [ -f "$CURRENT" ]; then
        ./palette.sh "$CURRENT" --write theme.conf
    else
        echo ":: skipping palette (palette.sh missing or wallpaper not found)" >&2
    fi
fi

# --------------------------------------------------------- screenshot ----
if [ -n "$SHOT" ]; then
    SHOOTER=""
    for c in grim spectacle scrot maim; do
        command -v "$c" >/dev/null && SHOOTER="$c" && break
    done

    if [ -z "$SHOOTER" ]; then
        echo "error: no screenshot tool found (install grim)" >&2
        exit 1
    fi

    echo ":: capturing to $OUT in ${DELAY}s using $SHOOTER"
    (
        sleep "$DELAY"
        case "$SHOOTER" in
            grim)      grim "$THEME_DIR/$OUT" ;;
            spectacle) spectacle -b -n -o "$THEME_DIR/$OUT" ;;
            scrot)     scrot -o "$THEME_DIR/$OUT" ;;
            maim)      maim "$THEME_DIR/$OUT" ;;
        esac
        echo
        echo ":: saved $OUT"
    ) &
fi

# ------------------------------------------------------------ preview ----
echo ":: launching greeter — close it with your compositor's close shortcut"
sddm-greeter-qt6 --test-mode --theme "$THEME_DIR"
