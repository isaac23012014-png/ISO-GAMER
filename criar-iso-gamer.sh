#!/bin/bash
# Gera uma ISO gamer (Debian 13 + XFCE). Rodar no Debian 13: sudo bash criar-iso-gamer.sh
set -e
[ "$(id -u)" -eq 0 ] || { echo "Rode com sudo"; exit 1; }

apt update
apt install -y live-build
mkdir -p iso-gamer && cd iso-gamer

lb config --distribution trixie --architectures amd64 \
  --archive-areas "main contrib non-free non-free-firmware" \
  --debian-installer none --binary-images iso-hybrid

# Programas e jogos
cat > config/package-lists/gamer.list.chroot <<'EOF'
xorg xfce4 xfce4-terminal thunar lightdm
network-manager-gnome pulseaudio pavucontrol firefox-esr
plank arc-theme papirus-icon-theme
calamares calamares-settings-debian
firmware-linux firmware-iwlwifi firmware-realtek firmware-atheros firmware-mediatek firmware-sof-signed
wine wine64 flatpak zram-tools sudo
supertuxkart supertux openttd luanti neverball
EOF

# Visual parecido com o Mac: tema, icones, botoes na esquerda e dock
X=config/includes.chroot/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml
mkdir -p $X config/includes.chroot/etc/skel/.config/autostart

cat > $X/xsettings.xml <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xsettings" version="1.0">
  <property name="Net" type="empty">
    <property name="ThemeName" type="string" value="Arc"/>
    <property name="IconThemeName" type="string" value="Papirus"/>
  </property>
</channel>
EOF

cat > $X/xfwm4.xml <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfwm4" version="1.0">
  <property name="general" type="empty">
    <property name="theme" type="string" value="Arc"/>
    <property name="button_layout" type="string" value="CHM|"/>
  </property>
</channel>
EOF

cat > config/includes.chroot/etc/skel/.config/autostart/plank.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Dock
Exec=plank
EOF

# Atalho para instalar Roblox (Sober) e o Wine de 32 bits, com internet
mkdir -p config/includes.chroot/usr/local/bin config/includes.chroot/usr/share/applications
cat > config/includes.chroot/usr/local/bin/instalar-extras <<'EOF'
#!/bin/bash
set -e
sudo dpkg --add-architecture i386
sudo apt update
sudo apt install -y wine32:i386
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user -y flathub org.vinegarhq.Sober
echo "Pronto! Aperte Enter para fechar."
read
EOF
chmod +x config/includes.chroot/usr/local/bin/instalar-extras

cat > config/includes.chroot/usr/share/applications/instalar-extras.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Instalar Roblox e Wine 32 bits
Exec=instalar-extras
Terminal=true
Categories=Game;
EOF

lb build
echo "ISO criada na pasta iso-gamer (arquivo .iso)"
