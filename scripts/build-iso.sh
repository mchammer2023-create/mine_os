#!/bin/bash
set -euo pipefail

# MineOS ISO Builder - builds mineos-24.04-amd64.iso
# Run as root on Ubuntu 24.04

DISTRO="noble"
ARCH="amd64"
WORK_DIR="/work"
CHROOT_DIR="${WORK_DIR}/chroot"
ISO_DIR="${WORK_DIR}/iso"
OUTPUT_DIR="${WORK_DIR}/output"
# Use GITHUB_WORKSPACE if available (GitHub Actions), otherwise use script directory
REPO_ROOT="${GITHUB_WORKSPACE:-$(dirname "$(realpath "$0")")/..}"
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

    # Build squashfs
    echo "=== Building filesystem.squashfs ==="
    mksquashfs "${CHROOT_DIR}" "${ISO_DIR}/casper/filesystem.squashfs" \
        -comp zstd -Xcompression-level 19 -noappend -processors $(nproc)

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

    # Create UEFI boot image
    echo "=== Creating UEFI boot image ==="
    dd if=/dev/zero of="${ISO_DIR}/efi.img" bs=1M count=32
    mkfs.vfat "${ISO_DIR}/efi.img"
    mmd -i "${ISO_DIR}/efi.img" ::EFI ::EFI/BOOT
    mcopy -i "${ISO_DIR}/efi.img" "${CHROOT_DIR}/usr/lib/grub/x86_64-efi-signed/grubx64.efi.signed" ::EFI/BOOT/BOOTX64.EFI 2>/dev/null || \
    mcopy -i "${ISO_DIR}/efi.img" "${CHROOT_DIR}/usr/lib/grub/x86_64-efi/grubx64.efi" ::EFI/BOOT/BOOTX64.EFI

    # Build ISO
    echo "=== Building ISO ==="
    xorriso -as mkisofs \
        -iso-level 3 -full-iso9660-filenames \
        -volid "MINEOS_24_04" \
        -output "${OUTPUT_DIR}/mineos-24.04-amd64.iso" \
        -eltorito-boot boot/grub/i386-pc/eltorito.img \
        -eltorito-catalog boot/grub/boot.cat \
        -no-emul-boot -boot-load-size 4 -boot-info-table \
        -eltorito-alt-boot -e efi.img -no-emul-boot -isohybrid-gpt-basdat \
        -append_partition 2 0xEF "${ISO_DIR}/efi.img" \
        "${ISO_DIR}"

    # Generate SHA256
    cd "${OUTPUT_DIR}"
    sha256sum mineos-24.04-amd64.iso > SHA256SUMS.txt

    echo "=== Build complete ==="
    echo "ISO: ${OUTPUT_DIR}/mineos-24.04-amd64.iso"
    echo "SHA256: $(cat SHA256SUMS.txt)"
}

main "$@"