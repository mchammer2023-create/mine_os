#!/bin/bash
set -euo pipefail

# MineOS ISO Builder - builds mineos-24.04-amd64.iso
# Run as root on Ubuntu 24.04

DISTRO="noble"
ARCH="amd64"
# Use GITHUB_WORKSPACE if available (GitHub Actions), otherwise use script directory
REPO_ROOT="${GITHUB_WORKSPACE:-$(dirname "$(realpath "$0")")/..}"
WORK_DIR="${REPO_ROOT}/work"
CHROOT_DIR="${WORK_DIR}/chroot"
ISO_DIR="${WORK_DIR}/iso"
OUTPUT_DIR="${WORK_DIR}/output"
PACKAGES_BASE="${REPO_ROOT}/config/packages-base.list"
PACKAGES_DESKTOP="${REPO_ROOT}/config/packages-desktop.list"
PACKAGES_EDU="${REPO_ROOT}/config/packages-edu-office.list"
FLATPAKS_LIST="${REPO_ROOT}/config/flatpaks.list"
CHROOT_HOOKS="${REPO_ROOT}/chroot-hooks"
BRANDING_DIR="${REPO_ROOT}/branding"
SCRIPTS_DIR="${REPO_ROOT}/scripts"

cleanup() {
    umount -R "${CHROOT_DIR}" 2>/dev/null || true
    umount -R "${ISO_DIR}" 2>/dev/null || true
}
trap cleanup EXIT

main() {
    echo "=== MineOS ISO Builder ==="
    echo "Work directory: ${WORK_DIR}"

    # Build deps already installed by workflow step
    # Clean previous build
    rm -rf "${WORK_DIR}"
    mkdir -p "${CHROOT_DIR}" "${ISO_DIR}/boot/grub" "${ISO_DIR}/casper" "${OUTPUT_DIR}"

    # Debootstrap minimal base system (no --include or --components to avoid parsing issues)
    echo "=== Debootstrapping ${DISTRO} ==="
    /usr/sbin/debootstrap --arch="${ARCH}" \
        "${DISTRO}" "${CHROOT_DIR}" http://archive.ubuntu.com/ubuntu/

    # Mount pseudo filesystems
    mount --bind /dev "${CHROOT_DIR}/dev"
    mount --bind /proc "${CHROOT_DIR}/proc"
    mount --bind /sys "${CHROOT_DIR}/sys"

    # Enable universe repository in chroot
    chroot "${CHROOT_DIR}" sed -i 's/^deb \(.*\) main$/deb \1 main universe/' /etc/apt/sources.list

    # Create directory structure in chroot /tmp
    mkdir -p "${CHROOT_DIR}/tmp/config" "${CHROOT_DIR}/tmp/scripts" "${CHROOT_DIR}/tmp/chroot-hooks" "${CHROOT_DIR}/tmp/branding"

    # Copy package lists to /tmp/config/
    cp "${PACKAGES_BASE}" "${PACKAGES_DESKTOP}" "${PACKAGES_EDU}" "${FLATPAKS_LIST}" "${CHROOT_DIR}/tmp/config/"

    # Copy scripts to /tmp/scripts/
    cp "${SCRIPTS_DIR}"/mineos-*.sh "${CHROOT_DIR}/tmp/scripts/"
    cp "${SCRIPTS_DIR}"/mineos-timer "${CHROOT_DIR}/tmp/scripts/"

    # Copy chroot hooks to /tmp/chroot-hooks/
    cp -r "${CHROOT_HOOKS}"/. "${CHROOT_DIR}/tmp/chroot-hooks/"

    # Copy branding to /tmp/branding/
    cp -r "${BRANDING_DIR}"/. "${CHROOT_DIR}/tmp/branding/"

    # Install ALL packages in chroot (base + desktop) to avoid debootstrap issues
    echo "=== Installing base and desktop packages in chroot ==="
    chroot "${CHROOT_DIR}" apt-get update
    chroot "${CHROOT_DIR}" apt-get install -y $(grep -h -v '^#' "${PACKAGES_BASE}" "${PACKAGES_DESKTOP}" | tr '\n' ' ')

    # Run chroot hooks from /tmp/chroot-hooks/
    echo "=== Running chroot hooks ==="
    for hook in "${CHROOT_DIR}/tmp/chroot-hooks"/*.sh; do
        [ -f "${hook}" ] || continue
        hook_name=$(basename "${hook}")
        echo "Running ${hook_name}..."
        chroot "${CHROOT_DIR}" /bin/bash "/tmp/chroot-hooks/${hook_name}"
    done

    # Install educational packages
    if [ -f "${PACKAGES_EDU}" ]; then
        echo "=== Installing educational packages ==="
        chroot "${CHROOT_DIR}" apt-get update
        chroot "${CHROOT_DIR}" apt-get install -y $(grep -h -v '^#' "${PACKAGES_EDU}" | tr '\n' ' ')
    fi

    # Setup GRUB
    echo "=== Configuring GRUB ==="
    chroot "${CHROOT_DIR}" grub-install --target=x86_64-efi --efi-directory=/boot/efi --bootloader-id=ubuntu --recheck --no-floppy 2>/dev/null || true
    chroot "${CHROOT_DIR}" grub-install --target=i386-pc --recheck /dev/sda 2>/dev/null || true
    chroot "${CHROOT_DIR}" update-grub

    # Clean chroot caches and unmount pseudo filesystems before squashfs
    echo "=== Cleaning chroot before squashfs ==="
    chroot "${CHROOT_DIR}" apt-get clean
    rm -rf "${CHROOT_DIR}/tmp/"* "${CHROOT_DIR}/var/lib/apt/lists/"*
    umount -R "${CHROOT_DIR}/dev" 2>/dev/null || true
    umount -R "${CHROOT_DIR}/proc" 2>/dev/null || true
    umount -R "${CHROOT_DIR}/sys" 2>/dev/null || true

    # Build squashfs (zstd level 3 is ~20x faster than level 19)
    echo "=== Building filesystem.squashfs ==="
    mksquashfs "${CHROOT_DIR}" "${ISO_DIR}/casper/filesystem.squashfs" \
        -comp zstd -Xcompression-level 3 -noappend -processors $(nproc)

    # Split squashfs into chunks under 4 GB (ISO 9660 per-file limit)
    SQUASHFS="${ISO_DIR}/casper/filesystem.squashfs"
    CHUNK_SIZE="3900M"
    if [ $(stat -c%s "$SQUASHFS") -gt $((3900 * 1024 * 1024)) ]; then
        echo "=== Splitting squashfs into ${CHUNK_SIZE} chunks ==="
        split -b "$CHUNK_SIZE" --numeric-suffixes=1 --suffix-length=2 \
            "$SQUASHFS" "${SQUASHFS}.chunk."
        rm "$SQUASHFS"
        echo "=== Squashfs split into chunks ==="
    fi

    # Copy kernel and initrd
    cp "${CHROOT_DIR}/boot/vmlinuz-"* "${ISO_DIR}/casper/vmlinuz"
    cp "${CHROOT_DIR}/boot/initrd.img-"* "${ISO_DIR}/casper/initrd"

    # Generate GRUB config for ISO
    cat > "${ISO_DIR}/boot/grub/grub.cfg" <<'GRUBEOF'
set default="0"
set timeout=10
menuentry "Install MineOS 24.04" {
    linux /casper/vmlinuz boot=casper quiet splash ---
    initrd /casper/initrd
}
menuentry "Try MineOS 24.04 (Live)" {
    linux /casper/vmlinuz boot=casper quiet splash ---
    initrd /casper/initrd
}
GRUBEOF

    # Build hybrid UEFI + BIOS ISO using grub-mkrescue
    echo "=== Building ISO ==="
    grub-mkrescue -o "${OUTPUT_DIR}/mineos-24.04-amd64.iso" "${ISO_DIR}" \
        -- -volid "MINEOS_24_04"

    # Generate SHA256
    cd "${OUTPUT_DIR}"
    sha256sum mineos-24.04-amd64.iso > SHA256SUMS.txt

    echo "=== Build complete ==="
    echo "ISO: ${OUTPUT_DIR}/mineos-24.04-amd64.iso"
    echo "SHA256: $(cat SHA256SUMS.txt)"
}

main "$@"