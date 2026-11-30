#!/bin/bash
set -euo pipefail

# Phase 2 & 3: Apply all branding (GRUB, Plymouth, Calamares, XFCE)
# Runs inside chroot during ISO build

echo "=== Applying MineOS branding ==="

# Install GRUB theme
echo "Installing GRUB theme..."
bash /tmp/branding/grub-minegrub/install.sh

# Install Plymouth theme
echo "Installing Plymouth theme..."
bash /tmp/branding/plymouth-minecraft/install.sh

# Install Calamares theme
echo "Installing Calamares theme..."
mkdir -p /usr/share/calamares/branding/mineos
cp /tmp/branding/calamares/* /usr/share/calamares/branding/mineos/
sed -i 's/^branding:.*/branding: mineos/' /etc/calamares/settings.conf 2>/dev/null || true

# Install XFCE desktop branding
echo "Installing XFCE desktop branding..."

# Wallpapers
mkdir -p /usr/share/backgrounds/mineos
cp /tmp/branding/xfce-desktop/wallpapers/*.svg /usr/share/backgrounds/mineos/
# Convert SVGs to PNG for compatibility (requires imagemagick, skip if not available)
for svg in /usr/share/backgrounds/mineos/*.svg; do
    [ -f "$svg" ] && convert "$svg" "${svg%.svg}.png" 2>/dev/null || true
done

# LightDM config
mkdir -p /etc/lightdm
cp /tmp/branding/xfce-desktop/lightdm-panorama.conf /etc/lightdm/lightdm-gtk-greeter.conf

# LightDM avatars
mkdir -p /usr/share/lightdm-gtk-greeter/avatars
cp /tmp/branding/xfce-desktop/avatars/*.svg /usr/share/lightdm-gtk-greeter/avatars/
for svg in /usr/share/lightdm-gtk-greeter/avatars/*.svg; do
    [ -f "$svg" ] && convert "$svg" "${svg%.svg}.png" 2>/dev/null || true
done

# XFCE panel (hotbar)
mkdir -p /etc/xdg/xfce4/panel
cp /tmp/branding/xfce-desktop/xfce4-panel-hotbar.xml /etc/xdg/xfce4/panel/default.xml

# Whisker menu
mkdir -p /etc/xdg/xfce4/panel/whiskermenu
cp /tmp/branding/xfce-desktop/whiskermenu-rc /etc/xdg/xfce4/panel/whiskermenu/default.rc

# GTK themes
mkdir -p /usr/share/themes/MineOS-GTK/gtk-3.0
mkdir -p /usr/share/themes/MineOS-GTK/gtk-4.0
cp /tmp/branding/xfce-desktop/gtk-3.0/gtk.css /usr/share/themes/MineOS-GTK/gtk-3.0/
cp /tmp/branding/xfce-desktop/gtk-4.0/gtk.css /usr/share/themes/MineOS-GTK/gtk-4.0/
cp /tmp/branding/xfce-desktop/index.theme /usr/share/themes/MineOS-GTK/

# Icon theme
mkdir -p /usr/share/icons/MineOS-Icons/apps/64
cp /tmp/branding/xfce-desktop/icons/index.theme /usr/share/icons/MineOS-Icons/
cp /tmp/branding/xfce-desktop/icons/apps/64/inventory-chest.png /usr/share/icons/MineOS-Icons/apps/64/

# Sound theme
mkdir -p /usr/share/sounds/MineOS/stereo
cp /tmp/branding/xfce-desktop/sound-theme-mineos.xml /usr/share/sounds/MineOS/index.xml
# Placeholder sound files (would be replaced with actual Minecraft sounds)
for sound in click pop orb anvil_break note_block creeper_hiss level_up; do
    touch "/usr/share/sounds/MineOS/stereo/${sound}.oga"
done

# Wallpaper cycle service/timer
mkdir -p /usr/local/bin
cp /tmp/branding/xfce-desktop/mineos-wallpaper-cycle.sh /usr/local/bin/
chmod +x /usr/local/bin/mineos-wallpaper-cycle.sh

mkdir -p /etc/systemd/user
cp /tmp/branding/xfce-desktop/mineos-wallpaper-cycle.service /etc/systemd/user/
cp /tmp/branding/xfce-desktop/mineos-wallpaper-cycle.timer /etc/systemd/user/

# Enable wallpaper timer for all users
systemctl --global enable mineos-wallpaper-cycle.timer 2>/dev/null || true

# Set default theme for new users
mkdir -p /etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml
cat > /etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml <<'XMLEOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xsettings" version="1.0">
  <property name="Net/ThemeName" type="string" value="MineOS-GTK"/>
  <property name="Net/IconThemeName" type="string" value="MineOS-Icons"/>
  <property name="Gtk/FontName" type="string" value="DejaVu Sans 11"/>
</channel>
XMLEOF

echo "=== MineOS branding applied ==="