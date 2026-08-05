#!/usr/bin/env bash
# palette.sh — derive a readable theme palette from an image.
#
# Dominant-colour extraction alone produces unusable results: a dark image
# yields a dark "lightest" colour and the text stops being legible. This
# script clamps luminance so the paper/ink pair always clears a contrast
# floor, and only then looks for an accent.
#
# usage:  ./palette.sh backgrounds/wall.png
#         ./palette.sh backgrounds/wall.png --write theme.conf

set -e

IMG="$1"
WRITE=""
[ "$2" = "--write" ] && WRITE="$3"

if [ -z "$IMG" ] || [ ! -f "$IMG" ]; then
    echo "usage: $0 <image> [--write theme.conf]" >&2
    exit 1
fi

if ! command -v magick >/dev/null && ! command -v convert >/dev/null; then
    echo "error: ImageMagick not found (pacman -S imagemagick)" >&2
    exit 1
fi

MAGICK=$(command -v magick || command -v convert)

# quantise to a small palette, emit "count #RRGGBB" per line
RAW=$("$MAGICK" "$IMG" -resize 400x400\! -colors 16 -unique-colors \
      -depth 8 -format "%c" histogram:info: 2>/dev/null \
      | grep -oE '#[0-9A-Fa-f]{6}' || true)

if [ -z "$RAW" ]; then
    echo "error: could not read colours from $IMG" >&2
    exit 1
fi

# --- helpers -------------------------------------------------------------
# luminance uses Rec.709 coefficients; saturation is HSV-style (max-min)/max

analyse() {
    awk '
    function hex2dec(h,  i,c,n,d) { n=0; for(i=1;i<=length(h);i++){ c=toupper(substr(h,i,1)); d=index("0123456789ABCDEF",c)-1; n=n*16+d } return n }
    {
        r = hex2dec(substr($0,2,2))
        g = hex2dec(substr($0,4,2))
        b = hex2dec(substr($0,6,2))
        lum = (0.2126*r + 0.7152*g + 0.0722*b) / 255
        mx = (r>g ? (r>b ? r : b) : (g>b ? g : b))
        mn = (r<g ? (r<b ? r : b) : (g<b ? g : b))
        sat = (mx == 0) ? 0 : (mx - mn) / mx
        printf "%s %.4f %.4f %d %d %d\n", $0, lum, sat, r, g, b
    }'
}

clamp_light() {   # $1 hex — force luminance >= 0.80
    awk -v hex="$1" '
    function hex2dec(h,  i,c,n,d) { n=0; for(i=1;i<=length(h);i++){ c=toupper(substr(h,i,1)); d=index("0123456789ABCDEF",c)-1; n=n*16+d } return n }
    function clamp(v) { return v > 255 ? 255 : (v < 0 ? 0 : int(v)) }
    BEGIN {
        r = hex2dec(substr(hex,2,2)); g = hex2dec(substr(hex,4,2)); b = hex2dec(substr(hex,6,2))
        lum = (0.2126*r + 0.7152*g + 0.0722*b) / 255
        if (lum < 0.80) { k = 0.80 / (lum < 0.02 ? 0.02 : lum); r*=k; g*=k; b*=k }
        printf "#%02X%02X%02X\n", clamp(r), clamp(g), clamp(b)
    }'
}

clamp_dark() {    # $1 hex — force luminance <= 0.09
    awk -v hex="$1" '
    function hex2dec(h,  i,c,n,d) { n=0; for(i=1;i<=length(h);i++){ c=toupper(substr(h,i,1)); d=index("0123456789ABCDEF",c)-1; n=n*16+d } return n }
    function clamp(v) { return v > 255 ? 255 : (v < 0 ? 0 : int(v)) }
    BEGIN {
        r = hex2dec(substr(hex,2,2)); g = hex2dec(substr(hex,4,2)); b = hex2dec(substr(hex,6,2))
        lum = (0.2126*r + 0.7152*g + 0.0722*b) / 255
        if (lum > 0.09) { k = 0.09 / lum; r*=k; g*=k; b*=k }
        printf "#%02X%02X%02X\n", clamp(r), clamp(g), clamp(b)
    }'
}

scale_hex() {     # $1 hex, $2 factor
    awk -v hex="$1" -v k="$2" '
    function hex2dec(h,  i,c,n,d) { n=0; for(i=1;i<=length(h);i++){ c=toupper(substr(h,i,1)); d=index("0123456789ABCDEF",c)-1; n=n*16+d } return n }
    function clamp(v) { return v > 255 ? 255 : (v < 0 ? 0 : int(v)) }
    BEGIN {
        r = hex2dec(substr(hex,2,2)) * k
        g = hex2dec(substr(hex,4,2)) * k
        b = hex2dec(substr(hex,6,2)) * k
        printf "#%02X%02X%02X\n", clamp(r), clamp(g), clamp(b)
    }'
}

# --- pick ----------------------------------------------------------------

TABLE=$(echo "$RAW" | analyse)

PAPER_RAW=$(echo "$TABLE" | sort -k2 -g | tail -1 | cut -d' ' -f1)
INK_RAW=$(echo "$TABLE"   | sort -k2 -g | head -1 | cut -d' ' -f1)

# accent: most saturated colour sitting in the mid-luminance band, so it
# reads against both paper and ink. fall back to a muted red.
ACCENT=$(echo "$TABLE" \
    | awk '$2 > 0.18 && $2 < 0.62 && $3 > 0.35' \
    | sort -k3 -g | tail -1 | cut -d' ' -f1)
[ -z "$ACCENT" ] && ACCENT="#8F2B22"

PAPER=$(clamp_light "$PAPER_RAW")
INK=$(clamp_dark "$INK_RAW")
PAPER_DIM=$(scale_hex "$PAPER" 0.88)
INK_SOFT=$(scale_hex "$INK" 1.9)

# --- output --------------------------------------------------------------

echo "paperColor=$PAPER"
echo "paperDimColor=$PAPER_DIM"
echo "inkColor=$INK"
echo "inkSoftColor=$INK_SOFT"
echo "accentColor=$ACCENT"

if [ -n "$WRITE" ] && [ -f "$WRITE" ]; then
    for pair in "paperColor=$PAPER" "paperDimColor=$PAPER_DIM" \
                "inkColor=$INK" "inkSoftColor=$INK_SOFT" "accentColor=$ACCENT"; do
        key="${pair%%=*}"
        sed -i "s|^${key}=.*|${pair}|" "$WRITE"
    done
    echo >&2
    echo ":: wrote palette to $WRITE" >&2
fi
