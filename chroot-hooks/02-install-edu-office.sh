#!/bin/bash
set -euo pipefail

# Phase 5: Install educational and office packages with age-tiered menu categories
# Runs inside chroot during ISO build

echo "=== Installing educational & office suite ==="

# Install packages from list
apt-get update
apt-get install -y $(grep -v '^#' /tmp/config/packages-edu-office.list | tr '\n' ' ')

# Create custom desktop menu categories for age tiers
mkdir -p /usr/share/desktop-directories

# Explore 6-8 directory
cat > /usr/share/desktop-directories/mineos-explore-6-8.directory <<'DIREOF'
[Desktop Entry]
Version=1.0
Type=Directory
Name=Explore 6-8
Icon=folder
Comment=Fun learning games for ages 6-8
DIREOF

# Build & Code 9-12 directory
cat > /usr/share/desktop-directories/mineos-build-code-9-12.directory <<'DIREOF'
[Desktop Entry]
Version=1.0
Type=Directory
Name=Build & Code 9-12
Icon=applications-development
Comment=Coding and creativity tools for ages 9-12
DIREOF

# Create & Office directory
cat > /usr/share/desktop-directories/mineos-create-office.directory <<'DIREOF'
[Desktop Entry]
Version=1.0
Type=Directory
Name=Create & Office
Icon=applications-office
Comment=Art, writing, and presentation tools
DIREOF

# Update desktop files with custom categories
# Explore 6-8: gcompris, tuxpaint, tuxmath, tuxtype, stellarium, marble, kalzium
for app in gcompris-qt tuxpaint tuxmath tuxtype stellarium marble kalzium; do
    desktop_file=$(find /usr/share/applications -name "${app}*.desktop" 2>/dev/null | head -1)
    if [ -n "$desktop_file" ]; then
        sed -i 's/^Categories=.*/Categories=Education;Kids;MineOS-Explore-6-8;/' "$desktop_file"
    fi
done

# Build & Code 9-12: kturtle, turbowarp (flatpak)
for app in kturtle; do
    desktop_file=$(find /usr/share/applications -name "${app}*.desktop" 2>/dev/null | head -1)
    if [ -n "$desktop_file" ]; then
        sed -i 's/^Categories=.*/Categories=Education;Development;Kids;MineOS-Build-Code-9-12;/' "$desktop_file"
    fi
done

# Create & Office: libreoffice-writer, calc, impress, tuxpaint
for app in libreoffice-writer libreoffice-calc libreoffice-impress tuxpaint; do
    desktop_file=$(find /usr/share/applications -name "${app}*.desktop" 2>/dev/null | head -1)
    if [ -n "$desktop_file" ]; then
        sed -i 's/^Categories=.*/Categories=Office;Graphics;Kids;MineOS-Create-Office;/' "$desktop_file"
    fi
done

# Update menu layout for XFCE
mkdir -p /etc/xdg/menus
cat > /etc/xdg/menus/xfce-applications.menu <<'MENUEOF'
<!DOCTYPE Menu PUBLIC "-//freedesktop//DTD Menu 1.0//EN"
 "http://www.freedesktop.org/standards/menu-spec/1.0/menu.dtd">
<Menu>
  <Name>Xfce</Name>
  <MergeFile type="parent">/etc/xdg/menus/xfce-applications.menu</MergeFile>
  <Menu>
    <Name>MineOS-Explore-6-8</Name>
    <Directory>mineos-explore-6-8.directory</Directory>
    <Include>
      <Category>MineOS-Explore-6-8</Category>
    </Include>
  </Menu>
  <Menu>
    <Name>MineOS-Build-Code-9-12</Name>
    <Directory>mineos-build-code-9-12.directory</Directory>
    <Include>
      <Category>MineOS-Build-Code-9-12</Category>
    </Include>
  </Menu>
  <Menu>
    <Name>MineOS-Create-Office</Name>
    <Directory>mineos-create-office.directory</Directory>
    <Include>
      <Category>MineOS-Create-Office</Category>
    </Include>
  </Menu>
</Menu>
MENUEOF

echo "=== Educational & office suite installed with age-tiered categories ==="