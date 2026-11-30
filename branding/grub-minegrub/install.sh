#!/bin/bash
set -euo pipefail

# Install Lxtharia/minegrub-theme as MineOS GRUB theme
THEME_DIR="/boot/grub/themes/minegrub"
REPO_URL="https://github.com/Lxtharia/minegrub-theme.git"
TMP_DIR="/tmp/minegrub-theme"

echo "=== Installing MineGRUB theme ==="

# Clone theme repository
rm -rf "${TMP_DIR}"
git clone --depth 1 "${REPO_URL}" "${TMP_DIR}"

# Install theme
mkdir -p "${THEME_DIR}"
cp -r "${TMP_DIR}/"* "${THEME_DIR}/"

# Configure GRUB to use theme
GRUB_DEFAULT="/etc/default/grub"
if grep -q '^GRUB_THEME=' "${GRUB_DEFAULT}"; then
    sed -i "s|^GRUB_THEME=.*|GRUB_THEME=\"${THEME_DIR}/theme.txt\"|" "${GRUB_DEFAULT}"
else
    echo "GRUB_THEME=\"${THEME_DIR}/theme.txt\"" >> "${GRUB_DEFAULT}"
fi

# Ensure GFXMODE is set for theme
if ! grep -q '^GRUB_GFXMODE=' "${GRUB_DEFAULT}"; then
    echo "GRUB_GFXMODE=1024x768" >> "${GRUB_DEFAULT}"
fi

# Update GRUB
update-grub

echo "=== MineGRUB theme installed ==="