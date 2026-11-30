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

# Wallpapers (SVG + PNG)
mkdir -p /usr/share/backgrounds/mineos
cp /tmp/branding/xfce-desktop/wallpapers/*.svg /usr/share/backgrounds/mineos/
# Convert SVGs to PNG for compatibility
for svg in /usr/share/backgrounds/mineos/*.svg; do
    [ -f "$svg" ] && convert "$svg" "${svg%.svg}.png" 2>/dev/null || true
done

# LightDM config
mkdir -p /etc/lightdm
cp /tmp/branding/xfce-desktop/lightdm/lightdm-gtk-greeter.conf /etc/lightdm/lightdm-gtk-greeter.conf

# LightDM avatars
mkdir -p /usr/share/mineos/avatars
cp /tmp/branding/xfce-desktop/avatars/*.svg /usr/share/mineos/avatars/
for svg in /usr/share/mineos/avatars/*.svg; do
    [ -f "$svg" ] && convert "$svg" "${svg%.svg}.png" 2>/dev/null || true
done
# Copy to lightdm avatar dir too
mkdir -p /usr/share/lightdm-gtk-greeter/avatars
cp /usr/share/mineos/avatars/*.png /usr/share/lightdm-gtk-greeter/avatars/ 2>/dev/null || true

# XFCE panel (hotbar) - copy panel config to skel
mkdir -p /etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml
cp /tmp/branding/xfce-desktop/panel/xfce4-panel.xml /etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml

# Whisker menu config
mkdir -p /etc/skel/.config/xfce4/panel/whiskermenu
cp /tmp/branding/xfce-desktop/panel/whiskermenu-rc /etc/skel/.config/xfce4/panel/whiskermenu/default.rc

# Panel background image (hotbar)
mkdir -p /usr/share/mineos/panel
cp /tmp/branding/xfce-desktop/panel/hotbar-bg.svg /usr/share/mineos/panel/
convert /usr/share/mineos/panel/hotbar-bg.svg /usr/share/mineos/panel/hotbar-bg.png 2>/dev/null || true

# Menu icon (inventory chest)
mkdir -p /usr/share/mineos/menu
cp /tmp/branding/xfce-desktop/panel/inventory-chest.svg /usr/share/mineos/menu/
convert /usr/share/mineos/menu/inventory-chest.svg /usr/share/mineos/menu/inventory-chest.png 2>/dev/null || true

# GTK themes
mkdir -p /usr/share/themes/MineOS-GTK/gtk-3.0
mkdir -p /usr/share/themes/MineOS-GTK/gtk-4.0
cp -r /tmp/branding/xfce-desktop/gtk-theme/MineOS-GTK/gtk-3.0/* /usr/share/themes/MineOS-GTK/gtk-3.0/
cp -r /tmp/branding/xfce-desktop/gtk-theme/MineOS-GTK/gtk-4.0/* /usr/share/themes/MineOS-GTK/gtk-4.0/
cp /tmp/branding/xfce-desktop/gtk-theme/MineOS-GTK/index.theme /usr/share/themes/MineOS-GTK/

# Icon theme
mkdir -p /usr/share/icons/MineOS-Icons
cp -r /tmp/branding/xfce-desktop/icon-theme/MineOS-Icons/* /usr/share/icons/MineOS-Icons/

# Cursor theme
mkdir -p /usr/share/icons/MineOS-Cursors
cp -r /tmp/branding/xfce-desktop/cursor-theme/MineOS-Cursors/* /usr/share/icons/MineOS-Cursors/

# Sound theme
mkdir -p /usr/share/sounds/MineOS/stereo
cp /tmp/branding/xfce-desktop/sounds/index.theme /usr/share/sounds/MineOS/
# Placeholder sound files (would be replaced with actual Minecraft sounds)
for sound in click pop orb anvil_break note_block creeper_hiss level_up; do
    touch "/usr/share/sounds/MineOS/stereo/${sound}.oga"
done

# Wallpaper cycle service/timer
mkdir -p /usr/local/bin
cp /tmp/branding/xfce-desktop/wallpapers/mineos-wallpaper-cycle.sh /usr/local/bin/
chmod +x /usr/local/bin/mineos-wallpaper-cycle.sh

mkdir -p /etc/systemd/user
cp /tmp/branding/xfce-desktop/wallpapers/mineos-wallpaper.service /etc/systemd/user/mineos-wallpaper-cycle.service
cp /tmp/branding/xfce-desktop/wallpapers/mineos-wallpaper.timer /etc/systemd/user/mineos-wallpaper-cycle.timer

# Enable wallpaper timer for all users
systemctl --global enable mineos-wallpaper-cycle.timer 2>/dev/null || true

# Set default theme for new users (xfce settings)
mkdir -p /etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml
cat > /etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml <<'XMLEOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xsettings" version="1.0">
  <property name="Net/ThemeName" type="string" value="MineOS-GTK"/>
  <property name="Net/IconThemeName" type="string" value="MineOS-Icons"/>
  <property name="Gtk/FontName" type="string" value="DejaVu Sans 11"/>
</channel>
XMLEOF

# XFCE desktop backdrop settings for default wallpaper
mkdir -p /etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml
cat > /etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml <<'XMLEOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfce4-desktop" version="1.0">
  <property name="backdrop" type="empty">
    <property name="screen0" type="empty">
      <property name="monitor0" type="empty">
        <property name="workspace0" type="empty">
          <property name="last-image" type="string" value="/usr/share/backgrounds/mineos/day.png"/>
          <property name="image-style" type="int" value="5"/>
        </property>
      </property>
    </property>
  </property>
</channel>
XMLEOF

# XFCE panel settings for hotbar
cat > /etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml <<'XMLEOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfce4-panel" version="1.0">
  <property name="panels" type="array">
    <value type="int" value="1"/>
    <property name="panel-1" type="empty">
      <property name="position" type="string" value="p=6;x=960;y=1032"/>
      <property name="length" type="uint" value="100"/>
      <property name="length-adjust" type="bool" value="true"/>
      <property name="size" type="uint" value="56"/>
      <property name="plugin-ids" type="array">
        <value type="int" value="1"/>
        <value type="int" value="2"/>
        <value type="int" value="3"/>
        <value type="int" value="4"/>
        <value type="int" value="5"/>
        <value type="int" value="6"/>
        <value type="int" value="7"/>
        <value type="int" value="8"/>
        <value type="int" value="9"/>
        <value type="int" value="10"/>
      </property>
      <property name="background-style" type="uint" value="1"/>
      <property name="background-image" type="string" value="/usr/share/mineos/panel/hotbar-bg.png"/>
      <property name="enter-opacity" type="uint" value="99"/>
      <property name="leave-opacity" type="uint" value="99"/>
      <property name="autohide-behavior" type="uint" value="0"/>
    </property>
  </property>
  <property name="plugins" type="array">
    <value type="int" value="1"/>
    <value type="int" value="2"/>
    <value type="int" value="3"/>
    <value type="int" value="4"/>
    <value type="int" value="5"/>
    <value type="int" value="6"/>
    <value type="int" value="7"/>
    <value type="int" value="8"/>
    <value type="int" value="9"/>
    <value type="int" value="10"/>
    <property name="plugin-1" type="empty">
      <property name="name" type="string" value="launcher"/>
      <property name="items" type="array">
        <value type="string" value="modrinth.desktop"/>
      </property>
    </property>
    <property name="plugin-2" type="empty">
      <property name="name" type="string" value="launcher"/>
      <property name="items" type="array">
        <value type="string" value="mcpelauncher.desktop"/>
      </property>
    </property>
    <property name="plugin-3" type="empty">
      <property name="name" type="string" value="launcher"/>
      <property name="items" type="array">
        <value type="string" value="prismlauncher.desktop"/>
      </property>
    </property>
    <property name="plugin-4" type="empty">
      <property name="name" type="string" value="launcher"/>
      <property name="items" type="array">
        <value type="string" value="youtube-kids.desktop"/>
      </property>
    </property>
    <property name="plugin-5" type="empty">
      <property name="name" type="string" value="launcher"/>
      <property name="items" type="array">
        <value type="string" value="brave-browser.desktop"/>
      </property>
    </property>
    <property name="plugin-6" type="empty">
      <property name="name" type="string" value="launcher"/>
      <property name="items" type="array">
        <value type="string" value="tuxpaint.desktop"/>
      </property>
    </property>
    <property name="plugin-7" type="empty">
      <property name="name" type="string" value="launcher"/>
      <property name="items" type="array">
        <value type="string" value="gcompris-qt.desktop"/>
      </property>
    </property>
    <property name="plugin-8" type="empty">
      <property name="name" type="string" value="launcher"/>
      <property name="items" type="array">
        <value type="string" value="libreoffice-writer.desktop"/>
      </property>
    </property>
    <property name="plugin-9" type="empty">
      <property name="name" type="string" value="launcher"/>
      <property name="items" type="array">
        <value type="string" value="org.xfce.thunar.desktop"/>
      </property>
    </property>
    <property name="plugin-10" type="empty">
      <property name="name" type="string" value="separator"/>
      <property name="expand" type="bool" value="true"/>
      <property name="style" type="uint" value="0"/>
    </property>
  </property>
</channel>
XMLEOF

echo "=== MineOS branding applied ==="