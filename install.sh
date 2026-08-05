#!/usr/bin/env bash
set -e

NAME="kanji"
DEST="/usr/share/sddm/themes/$NAME"

echo ":: installing dependencies"
if command -v pacman >/dev/null; then
    sudo pacman -S --needed --noconfirm \
        sddm qt6-svg qt6-declarative qt6-multimedia-ffmpeg qt6-imageformats
else
    echo "   pacman not found — install SDDM and Qt6 svg/declarative/imageformats manually"
fi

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

echo
echo "done."
echo "  wallpaper : sudo cp YOUR.png $DEST/backgrounds/wall.png"
echo "  settings  : sudo nano $DEST/theme.conf"
echo "  preview   : sddm-greeter-qt6 --test-mode --theme $DEST"
echo "              (close it with your compositor's close shortcut)"
