#!/bin/bash
set -euo pipefail

# Phase 6: Install Minecraft suite (Flatpaks, FPS profile, first-boot wizard)
# Runs inside chroot during ISO build

echo "=== Installing Minecraft suite ==="

# Install Flatpak and add Flathub
apt-get update
apt-get install -y flatpak
flatpak remote-add --if-not-exists --system flathub https://flathub.org/repo/flathub.flatpakrepo

# Install Minecraft Flatpaks system-wide
echo "Installing Flatpaks..."
flatpak install --system --noninteractive -y flathub \
    com.modrinth.ModrinthApp \
    org.prismlauncher.PrismLauncher \
    io.mrarm.mcpelauncher \
    org.turbowarp.TurboWarp

# Pre-seed Fabric + Sodium + Lithium + FerriteCore profile in /etc/skel
echo "Pre-seeding FPS profile..."
MINECRAFT_DIR="/etc/skel/.minecraft"
mkdir -p "${MINECRAFT_DIR}/mods"
mkdir -p "${MINECRAFT_DIR}/versions"

# Create a launcher profile JSON for Prism
PRISM_DIR="/etc/skel/.local/share/PrismLauncher"
mkdir -p "${PRISM_DIR}/instances/Fabric-FPS"

# Create instance configuration for optimized Fabric profile
cat > "${PRISM_DIR}/instances/Fabric-FPS/minecraft" <<'PROFILEEOF'
{
  "name": "Fabric-FPS",
  "type": "fabric",
  "gameVersion": "1.21.1",
  "loaderVersion": "0.16.10",
  "javaVersion": 21,
  "jvmArgs": ["-Xmx2048M", "-Xms1024M"],
  "mods": [
    {"name": "fabric-api", "version": "0.115.0"},
    {"name": "sodium", "version": "0.6.5"},
    {"name": "lithium", "version": "0.13.0"},
    {"name": "ferritecore", "version": "6.1.0"}
  ]
}
PROFILEEOF

# Create first-boot autostart entry
mkdir -p /etc/xdg/autostart
cat > /etc/xdg/autostart/mineos-firstboot-wizard.desktop <<'AUTOSTARTEOF'
[Desktop Entry]
Type=Application
Name=MineOS Welcome Wizard
Exec=/usr/local/bin/mineos-firstboot-wizard.sh
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
OnlyShowIn=XFCE;
AUTOSTARTEOF

# Install mineos-java-ram.sh and mineos-firstboot-wizard.sh to /usr/local/bin
mkdir -p /usr/local/bin
cp /tmp/scripts/mineos-java-ram.sh /usr/local/bin/mineos-java-ram.sh
cp /tmp/scripts/mineos-firstboot-wizard.sh /usr/local/bin/mineos-firstboot-wizard.sh
chmod +x /usr/local/bin/mineos-java-ram.sh /usr/local/bin/mineos-firstboot-wizard.sh

# Create a wrapper script for Prism that auto-sets Java RAM
cat > /usr/local/bin/mineos-prism <<'WRAPPEREOF'
#!/bin/bash
# MineOS Prism Launcher wrapper with auto Java RAM
RAM_ARGS=$(/usr/local/bin/mineos-java-ram.sh)
export PRISM_JAVA_ARGS="${RAM_ARGS} -Xms1024M"
exec flatpak run org.prismlauncher.PrismLauncher "$@"
WRAPPEREOF
chmod +x /usr/local/bin/mineos-prism

# Update Prism desktop entry to use wrapper
sed -i 's|^Exec=.*|Exec=/usr/local/bin/mineos-prism|' /usr/share/applications/prism.desktop 2>/dev/null || true

echo "=== Minecraft suite installed ==="