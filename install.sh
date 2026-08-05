#!/usr/bin/env bash
set -e

THEME_NAME="kubi"
DEST="/usr/share/sddm/themes/$THEME_NAME"

echo ":: Bağımlılıklar kontrol ediliyor..."
sudo pacman -S --needed --noconfirm \
    sddm qt6-svg qt6-declarative qt6-multimedia-ffmpeg qt6-imageformats

echo ":: Tema kopyalanıyor -> $DEST"
sudo mkdir -p "$DEST"
sudo cp -rf ./Main.qml ./theme.conf ./metadata.desktop "$DEST/"
sudo mkdir -p "$DEST/backgrounds"
if compgen -G "./backgrounds/*" > /dev/null; then
    sudo cp -rf ./backgrounds/* "$DEST/backgrounds/"
fi

echo ":: SDDM yapılandırılıyor..."
sudo mkdir -p /etc/sddm.conf.d
printf '[Theme]\nCurrent=%s\n' "$THEME_NAME" | sudo tee /etc/sddm.conf.d/10-theme.conf > /dev/null

echo
echo "Tamam."
echo "Duvar kağıdı:  sudo cp SENIN.jpg $DEST/backgrounds/wall.jpg"
echo "Renk/ayar:     sudo nano $DEST/theme.conf"
echo "Önizleme:      sddm-greeter-qt6 --test-mode --theme $DEST"
echo "               (kapatmak için o pencerede Super+Q)"
