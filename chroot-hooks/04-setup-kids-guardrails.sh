#!/bin/bash
set -euo pipefail

# Phase 4: Setup kid guardrails (YouTube Kids, CleanBrowsing DNS, mineos-timer)
# Runs inside chroot during ISO build

echo "=== Setting up MineOS kid guardrails ==="

# Install YouTube Kids standalone launcher
mkdir -p /usr/share/applications
cat > /usr/share/applications/youtube-kids.desktop <<'DESKTOPEOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=YouTube Kids
Comment=Safe video watching for kids
Exec=brave-browser --app=https://www.youtubekids.com --profile-directory=Default --class=YouTube-Kids
Icon=video-display
Terminal=false
Categories=AudioVideo;Video;Kids;
StartupNotify=true
StartupWMClass=YouTube-Kids
DESKTOPEOF

# Create Modrinth launcher desktop entry
cat > /usr/share/applications/modrinth.desktop <<'DESKTOPEOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Modrinth
Comment=Minecraft mod manager and launcher
Exec=flatpak run com.modrinth.ModrinthApp
Icon=com.modrinth.ModrinthApp
Terminal=false
Categories=Game;Kids;
StartupNotify=true
DESKTOPEOF

# Create Bedrock launcher desktop entry
cat > /usr/share/applications/bedrock.desktop <<'DESKTOPEOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Minecraft Bedrock
Comment=Minecraft Bedrock Edition launcher
Exec=flatpak run io.mrarm.mcpelauncher
Icon=io.mrarm.mcpelauncher
Terminal=false
Categories=Game;Kids;
StartupNotify=true
DESKTOPEOF

# Create Prism Launcher desktop entry
cat > /usr/share/applications/prism.desktop <<'DESKTOPEOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Prism Launcher
Comment=Minecraft Java Edition launcher with Fabric/Sodium
Exec=flatpak run org.prismlauncher.PrismLauncher
Icon=org.prismlauncher.PrismLauncher
Terminal=false
Categories=Game;Kids;
StartupNotify=true
DESKTOPEOF

# Lock CleanBrowsing Family DNS
mkdir -p /etc/NetworkManager/conf.d
cat > /etc/NetworkManager/conf.d/99-mineos-dns.conf <<'DNSEOF'
[main]
dns=none

[global-dns-domain-*]
servers=185.228.168.168,185.228.169.168
DNSEOF

# Make DNS config immutable
chown root:root /etc/NetworkManager/conf.d/99-mineos-dns.conf
chmod 444 /etc/NetworkManager/conf.d/99-mineos-dns.conf
chattr +i /etc/NetworkManager/conf.d/99-mineos-dns.conf 2>/dev/null || true

# Install mineos-timer script
mkdir -p /usr/local/bin
cp /tmp/scripts/mineos-timer /usr/local/bin/mineos-timer
chmod 755 /usr/local/bin/mineos-timer

# Configure sudoers for mineos-timer (passwordless for admin group)
cat > /etc/sudoers.d/mineos-timer <<'SUDOEOF'
# MineOS: Allow admin group to run mineos-timer without password
%admin ALL=(ALL) NOPASSWD: /usr/local/bin/mineos-timer
SUDOEOF
chmod 440 /etc/sudoers.d/mineos-timer

# Disable sudo for regular users (they must ask parent/admin)
# This is handled by not adding kids to admin/sudo group during first-boot wizard

echo "=== Kid guardrails configured ==="