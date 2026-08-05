#!/usr/bin/env bash
set -e

NAME="kanji"
DEST="/usr/share/sddm/themes/$NAME"

# ------------------------------------------------------------------ ink ----
# Renkler yalniz interaktif terminalde ve NO_COLOR yoksa acilir;
# loglara/pipelara kacan cikti temiz kalir. (https://no-color.org)
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
    B=$'\e[1m'          # bold          — degerler
    D=$'\e[2m'          # dim           — ikincil metin
    R=$'\e[31m'         # red           — accent (tema kirmizisi)
    G=$'\e[32m'         # green         — basari
    Y=$'\e[33m'         # yellow        — uyari
    X=$'\e[0m'          # reset
else
    B=""; D=""; R=""; G=""; Y=""; X=""
fi

say()  { printf '%s\n' "$*"; }
step() { printf '\n%s::%s %s\n' "$R" "$X" "$*"; }
ok()   { printf '   %s+%s %s\n' "$G" "$X" "$*"; }
warn() { printf '   %s!%s %s\n' "$Y" "$X" "$*"; }
note() { printf '   %s%s%s\n' "$D" "$*" "$X"; }
ask()  { printf '   %s?%s %s' "$R" "$X" "$1"; read -r "$2"; }

say ""
say "  ${B}kanji${X} ${D}— manga-panel SDDM theme${X}"
say "  ${D}──────────────────────────────${X}"

# ---------------------------------------------------------------- deps ----
step "installing dependencies"
if command -v pacman >/dev/null; then
    sudo pacman -S --needed --noconfirm \
        sddm qt6-svg qt6-declarative qt6-multimedia-ffmpeg qt6-imageformats
else
    warn "pacman not found — install SDDM and Qt6 svg/declarative/imageformats manually"
fi

# ------------------------------------------------------------ wallpaper ----
WALL=""
if compgen -G "./backgrounds/*.png" > /dev/null || compgen -G "./backgrounds/*.jpg" > /dev/null; then
    WALL=$(ls ./backgrounds/*.png ./backgrounds/*.jpg 2>/dev/null | head -1)
fi

step "wallpaper"
note "blank keeps ${WALL:-none}"
ask "path: " CUSTOM
if [ -n "$CUSTOM" ]; then
    if [ -f "$CUSTOM" ]; then
        mkdir -p ./backgrounds
        EXT="${CUSTOM##*.}"
        cp -f "$CUSTOM" "./backgrounds/wall.$EXT"
        WALL="./backgrounds/wall.$EXT"
        sed -i "s|^background=.*|background=backgrounds/wall.$EXT|" theme.conf
        ok "using ${B}$WALL${X}"
    else
        warn "not found, keeping current"
    fi
else
    ok "keeping ${B}${WALL:-none}${X}"
fi

# ------------------------------------------------------------- position ----
step "panel position"
say "     ${B}1${X}${D}) left    — subject sits right of centre${X}"
say "     ${B}2${X}${D}) centre  — symmetric artwork${X}"
say "     ${B}3${X}${D}) right   — subject sits left of centre${X}"
ask "choice [1]: " POS
case "$POS" in
    2) POSVAL="center" ;;
    3) POSVAL="right"  ;;
    *) POSVAL="left"   ;;
esac
sed -i "s|^panelPosition=.*|panelPosition=$POSVAL|" theme.conf
grep -q '^panelPosition=' theme.conf || echo "panelPosition=$POSVAL" >> theme.conf
ok "${B}$POSVAL${X}"

# -------------------------------------------------------------- palette ----
if [ -n "$WALL" ] && [ -f "$WALL" ]; then
    step "palette"
    ask "derive colours from the wallpaper? [Y/n]: " DOPAL
    if [[ ! "$DOPAL" =~ ^[Nn]$ ]]; then
        if [ -x ./palette.sh ]; then
            if ./palette.sh "$WALL" --write theme.conf; then
                ok "palette derived from ${B}$WALL${X}"
            else
                warn "extraction failed, keeping the current palette"
            fi
        else
            warn "palette.sh missing or not executable — keeping current palette"
        fi
    else
        ok "keeping shipped palette"
    fi
fi

# --------------------------------------------------------------- deploy ----
step "copying theme to ${B}$DEST${X}"
sudo mkdir -p "$DEST/backgrounds"
sudo cp -rf ./Main.qml ./theme.conf ./metadata.desktop "$DEST/"
if compgen -G "./backgrounds/*" > /dev/null; then
    sudo cp -rf ./backgrounds/* "$DEST/backgrounds/"
fi
# metadata.desktop Screenshot=screenshots/preview.png dosyasina isaret eder;
# klasor kopyalanmazsa KDE'nin tema listesi onizlemesiz kalir.
if [ -f ./screenshots/preview.png ]; then
    sudo mkdir -p "$DEST/screenshots"
    sudo cp -f ./screenshots/preview.png "$DEST/screenshots/"
fi
ok "done"

step "pointing SDDM at the theme"
sudo mkdir -p /etc/sddm.conf.d
printf '[Theme]\nCurrent=%s\n' "$NAME" | sudo tee /etc/sddm.conf.d/10-theme.conf > /dev/null

# /etc/sddm.conf takes precedence over everything in /etc/sddm.conf.d, so a
# stale [Theme] entry there silently wins and the install appears to do
# nothing. Rewrite it in place rather than deleting the file, since it may
# hold unrelated settings.
if [ -f /etc/sddm.conf ] && grep -q '^\s*Current\s*=' /etc/sddm.conf; then
    OLD=$(grep -m1 '^\s*Current\s*=' /etc/sddm.conf | cut -d= -f2 | tr -d ' ')
    if [ "$OLD" != "$NAME" ]; then
        warn "/etc/sddm.conf already selects '${B}$OLD${X}' and overrides conf.d"
        sudo cp /etc/sddm.conf /etc/sddm.conf.bak
        sudo sed -i "s|^\s*Current\s*=.*|Current=$NAME|" /etc/sddm.conf
        ok "updated it to '${B}$NAME${X}' (backup at /etc/sddm.conf.bak)"
    fi
fi
ok "SDDM will use ${B}$NAME${X} on next start"

say ""
say "  ${D}──────────────────────────────${X}"
say "  ${G}done.${X}"
say "  ${D}settings :${X} sudo nano $DEST/theme.conf"
say "  ${D}preview  :${X} sddm-greeter-qt6 --test-mode --theme $DEST"
say "  ${D}           (close it with your compositor's close shortcut)${X}"
say ""
