# MineOS End-to-End Execution Plan

- [x] **Phase 0: Security & Repo Bootstrap**
  - Create `.gitignore` ignoring `credetials/`, `credentials/`, `*.key`, `*.pem`, `*.token`, `*.iso`, and `work/`.
  - Silently read the GitHub token from `credetials/` or `credentials/`, initialize/connect git remote `origin` (`https://github.com/mchammer2023-create/mine-os.git`), pull/rebase if remote history exists, create all directories (`config/`, `branding/{grub-minegrub,plymouth-minecraft,calamares,xfce-desktop}`, `chroot-hooks/`, `scripts/`, `.github/workflows/`), and push Phase 0.

- [x] **Phase 1: Core Package Lists & Base ISO Builder**
  - Create `config/packages-base.list` (`ubuntu-standard`, `linux-generic`, `xfce4`, `xfce4-goodies`, `lightdm`, `lightdm-gtk-greeter`, `calamares`, `calamares-settings-ubuntu`, `network-manager`, `zram-config`, `earlyoom`, `flatpak`, `pipewire`, `pipewire-pulse`, `mesa-utils`, `libgl1-mesa-dri`, `openjdk-21-jre`, `zenity`, `curl`, `ca-certificates`).
  - Create `scripts/build-iso.sh` (`debootstrap` Ubuntu 24.04 `noble`, mounts `/dev`, `/proc`, `/sys`, runs `chroot-hooks/*.sh`, builds `filesystem.squashfs` with `zstd` compression, generates UEFI + BIOS bootable `mineos-24.04-amd64.iso` with `xorriso`).
  - Validate with `bash -n scripts/build-iso.sh`, commit, and push.

- [x] **Phase 2: Minecraft Bootloader, Plymouth Splash & Calamares Installer**
  - Create `branding/grub-minegrub/install.sh` to clone/install `Lxtharia/minegrub-theme` into `/boot/grub/themes/minegrub` and configure `/etc/default/grub`.
  - Create `branding/plymouth-minecraft/install.sh` to clone/install `nikp123/minecraft-plymouth-theme` as the default Plymouth splash.
  - Create `branding/calamares/` stylesheet (`stylesheet.qss`), `branding.desc`, and 5 kid-friendly HTML/QML slides introducing MineOS, Minecraft, Kids Guardrails, Art/Coding, and School Tools.
  - Commit and push Phase 2.

- [x] **Phase 3: Minecraft Desktop, 9-Slot Hotbar, Avatars, Sounds & Day/Night Cycle**
  - Create `branding/xfce-desktop/` assets: LightDM panorama config + 6 square SVG/PNG character avatars (`Steve`, `Alex`, `Creeper`, `Fox`, `Axolotl`, `Bee`), 9-slot centered bottom hotbar panel layout (`Modrinth`, `Bedrock`, `Prism`, `YouTube Kids`, `Brave`, `Tux Paint`, `GCompris`, `LibreOffice Writer`, `Files`), Inventory Chest Whisker menu categories (`Play`, `Explore 6-8`, `Build & Code 9-12`, `Create & Office`, `Web`), Day/Sunset/Night wallpaper systemd user timer, and Minecraft click/pop/orb sound theme mapping.
  - Create `chroot-hooks/05-apply-branding.sh` to install all Phase 2 and Phase 3 themes into `/etc/skel` and system paths.
  - Validate with `bash -n`, commit, and push Phase 3.

- [ ] **Phase 4: Brave Browser, YouTube Kids App & `sudo`-Locked Kid Guardrails**
  - Create `chroot-hooks/01-install-brave.sh` using Brave's official apt keyring (`/usr/share/keyrings/brave-browser-archive-keyring.gpg`) and repository, plus `root`-owned `/etc/brave/policies/managed/mineos-kids.json` (`ForceYouTubeRestrict: 2`, `ForceGoogleSafeSearch: true`, disabling Brave Wallet, Rewards, Tor, and AI Chat) and curated kid bookmarks.
  - Create `chroot-hooks/04-setup-kids-guardrails.sh` to install the standalone **YouTube Kids** `.desktop` launcher (`brave-browser --app=https://www.youtubekids.com`), lock CleanBrowsing Family DNS (`185.228.168.168`, `185.228.169.168`) in `/etc/NetworkManager/conf.d/99-mineos-dns.conf`, and install `scripts/mineos-timer` (`/usr/local/bin/mineos-timer`) for `sudo`-locked Creeper Bedtime warnings/locks.
  - Validate JSON and Bash scripts, commit, and push Phase 4.

- [ ] **Phase 5: LibreOffice & Age-Tiered Educational Suite (Ages 6–12)**
  - Create `config/packages-edu-office.list` (`libreoffice-writer`, `libreoffice-calc`, `libreoffice-impress`, `gcompris-qt`, `tuxpaint`, `tuxmath`, `tuxtype`, `kturtle`, `stellarium`, `marble`, `kalzium`).
  - Create `chroot-hooks/02-install-edu-office.sh` to install apt packages cleanly and assign custom desktop menu categories for **Explore (Ages 6–8)** and **Build & Code (Ages 9–12)**.
  - Validate with `bash -n`, commit, and push Phase 5.

- [ ] **Phase 6: Minecraft Java, Bedrock, Modrinth, FPS Preset & First-Boot Wizard**
  - Create `config/flatpaks.list` (`com.modrinth.ModrinthApp`, `org.prismlauncher.PrismLauncher`, `io.mrarm.mcpelauncher`, `org.turbowarp.TurboWarp`).
  - Create `scripts/mineos-java-ram.sh` (auto-caps Java `-Xmx` to `2048M` on <=4 GB RAM or `3584M` on <=8 GB RAM) and `scripts/mineos-firstboot-wizard.sh` (graphical Zenity welcome chest guiding kids/parents through Microsoft Java and Google Play Bedrock sign-in on first login).
  - Create `chroot-hooks/03-install-minecraft.sh` to add Flathub, pre-install all 4 Flatpaks system-wide, pre-seed a Fabric + Sodium + Lithium + FerriteCore profile in `/etc/skel`, and enable the first-boot autostart entry.
  - Validate with `bash -n`, commit, and push Phase 6.

- [ ] **Phase 7: GitHub Actions Cloud ISO Builder & Release Trigger**
  - Create `.github/workflows/build-iso.yml` triggered on `workflow_dispatch` and pushes to `main` touching build files. Free disk space on the runner first, install `debootstrap`, `squashfs-tools`, `xorriso`, `grub-pc-bin`, `grub-efi-amd64-bin`, `mtools`, run `sudo bash scripts/build-iso.sh`, generate `SHA256SUMS.txt`, and upload `mineos-24.04-amd64.iso` to GitHub Releases via `softprops/action-gh-release@v2`.
  - Commit and push Phase 7, verify the GitHub Actions workflow starts cleanly, and report the Releases URL.
