#!/bin/bash
set -euo pipefail

# Install nikp123/minecraft-plymouth-theme as MineOS boot splash
THEME_NAME="minecraft"
THEME_DIR="/usr/share/plymouth/themes/${THEME_NAME}"
REPO_URL="https://github.com/nikp123/minecraft-plymouth-theme.git"
TMP_DIR="/tmp/minecraft-plymouth-theme"

echo "=== Installing Minecraft Plymouth theme ==="

# Clone theme repository
rm -rf "${TMP_DIR}"
git clone --depth 1 "${REPO_URL}" "${TMP_DIR}"

# Install theme
mkdir -p "${THEME_DIR}"
cp -r "${TMP_DIR}/"* "${THEME_DIR}/"

# Find the .plymouth file
PLYMOUTH_FILE=$(find "${THEME_DIR}" -name "*.plymouth" -type f | head -n 1)
if [ -z "${PLYMOUTH_FILE}" ]; then
    echo "ERROR: No .plymouth file found in theme"
    exit 1
fi

# Set as default Plymouth theme using update-alternatives (standard Debian/Ubuntu way)
THEME_NAME=$(basename "${PLYMOUTH_FILE}" .plymouth)
update-alternatives --install /usr/share/plymouth/themes/default.plymouth default.plymouth "${THEME_DIR}/${THEME_NAME}.plymouth" 100
update-alternatives --set default.plymouth "${THEME_DIR}/${THEME_NAME}.plymouth"

# Update initramfs
update-initramfs -u

echo "=== Minecraft Plymouth theme installed ==="