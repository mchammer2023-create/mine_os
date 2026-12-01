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

# Set as default Plymouth theme
PLYMOUTH_SET_THEME=$(command -v plymouth-set-default-theme || true)
if [ -z "${PLYMOUTH_SET_THEME}" ]; then
    echo "ERROR: plymouth-set-default-theme not found in PATH"
    echo "Searching for plymouth binaries..."
    find /usr -name "plymouth*" -type f 2>/dev/null | head -20
    exit 1
fi
"${PLYMOUTH_SET_THEME}" -R "$(basename "${PLYMOUTH_FILE}" .plymouth)"

# Update initramfs
update-initramfs -u

echo "=== Minecraft Plymouth theme installed ==="