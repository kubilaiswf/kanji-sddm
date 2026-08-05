#!/usr/bin/env bash
set -e

NAME="kanji"
DEST="/usr/share/sddm/themes/$NAME"

# ---------------------------------------------------------------- deps ----
echo ":: installing dependencies"
if command -v pacman >/dev/null; then
    sudo pacman -S --needed --noconfirm \
        sddm qt6-svg qt6-declarative qt6-multimedia-ffmpeg qt6-imageformats
else
    echo "   pacman not found — install SDDM and Qt6 svg/declarative/imageformats manually"
fi

# ------------------------------------------------------------ wallpaper ----
WALL=""
if compgen -G "./backgrounds/*.png" > /dev/null || compgen -G "./backgrounds/*.jpg" > /dev/null; then
    WALL=$(ls ./backgrounds/*.png ./backgrounds/*.jpg 2>/dev/null | head -1)
fi

echo
read -rp "wallpaper path (blank keeps ${WALL:-none}): " CUSTOM
if [ -n "$CUSTOM" ]; then
    if [ -f "$CUSTOM" ]; then
        mkdir -p ./backgrounds
        EXT="${CUSTOM##*.}"
        cp -f "$CUSTOM" "./backgrounds/wall.$EXT"
        WALL="./backgrounds/wall.$EXT"
        sed -i "s|^background=.*|background=backgrounds/wall.$EXT|" theme.conf
        echo "   using $WALL"
    else
        echo "   not found, keeping current"
    fi
fi

# ------------------------------------------------------------- position ----
echo
echo "panel position:"
echo "  1) left    — subject sits right of centre"
echo "  2) centre  — symmetric artwork"
echo "  3) right   — subject sits left of centre"
read -rp "choice [1]: " POS
case "$POS" in
    2) POSVAL="center" ;;
    3) POSVAL="right"  ;;
    *) POSVAL="left"   ;;
esac
sed -i "s|^panelPosition=.*|panelPosition=$POSVAL|" theme.conf
grep -q '^panelPosition=' theme.conf || echo "panelPosition=$POSVAL" >> theme.conf
echo "   $POSVAL"

# -------------------------------------------------------------- palette ----
if [ -n "$WALL" ] && [ -f "$WALL" ]; then
    echo
    read -rp "derive colours from the wallpaper? [Y/n]: " DOPAL
    if [[ ! "$DOPAL" =~ ^[Nn]$ ]]; then
        if [ -x ./palette.sh ]; then
            ./palette.sh "$WALL" --write theme.conf || \
                echo "   extraction failed, keeping the current palette"
        else
            echo "   palette.sh missing or not executable — keeping current palette"
        fi
    fi
fi

# --------------------------------------------------------------- deploy ----
echo
echo ":: copying theme to $DEST"
sudo mkdir -p "$DEST/backgrounds"
sudo cp -rf ./Main.qml ./theme.conf ./metadata.desktop "$DEST/"
[ -f ./preview.png ] && sudo cp -f ./preview.png "$DEST/"
if compgen -G "./backgrounds/*" > /dev/null; then
    sudo cp -rf ./backgrounds/* "$DEST/backgrounds/"
fi

echo ":: pointing SDDM at the theme"
sudo mkdir -p /etc/sddm.conf.d
printf '[Theme]\nCurrent=%s\n' "$NAME" | sudo tee /etc/sddm.conf.d/10-theme.conf > /dev/null

# /etc/sddm.conf takes precedence over everything in /etc/sddm.conf.d, so a
# stale [Theme] entry there silently wins and the install appears to do
# nothing. Rewrite it in place rather than deleting the file, since it may
# hold unrelated settings.
if [ -f /etc/sddm.conf ] && grep -q '^\s*Current\s*=' /etc/sddm.conf; then
    OLD=$(grep -m1 '^\s*Current\s*=' /etc/sddm.conf | cut -d= -f2 | tr -d ' ')
    if [ "$OLD" != "$NAME" ]; then
        echo "   /etc/sddm.conf already selects '$OLD' and overrides conf.d"
        sudo cp /etc/sddm.conf /etc/sddm.conf.bak
        sudo sed -i "s|^\s*Current\s*=.*|Current=$NAME|" /etc/sddm.conf
        echo "   updated it to '$NAME' (backup at /etc/sddm.conf.bak)"
    fi
fi

echo
echo "done."
echo "  settings : sudo nano $DEST/theme.conf"
echo "  preview  : sddm-greeter-qt6 --test-mode --theme $DEST"
echo "             (close it with your compositor's close shortcut)"
