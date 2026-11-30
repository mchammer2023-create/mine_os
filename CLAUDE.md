# CLAUDE.md — MineOS Autonomous Build Rules

## Mission
Build **MineOS**, an Ubuntu 24.04 LTS (`noble`) Linux distribution optimized for older Intel/AMD PCs, styled like Minecraft from boot to desktop, tailored for kids up to age 12, and compiled automatically via GitHub Actions into a downloadable GitHub Release ISO.

## Strict Guardrails for Free LLMs
1. **Modular File Ceiling:** Every script, config, QML, and workflow file MUST stay **under 150 lines**. Split complex tasks into small, single-purpose scripts.
2. **Credential Protection (Windows / Git Bash):**
   - NEVER print, echo, cat, or commit anything inside `credetials/` or `credentials/`.
   - Ensure `.gitignore` blocks `credetials/`, `credentials/`, `*.key`, `*.pem`, `*.token`, `*.iso`, and `work/` BEFORE staging any files.
   - Read the GitHub token silently via shell variables (`TOKEN=$(cat credetials/* credentials/* 2>/dev/null | tr -d '\r\n' | head -n 1)`) to configure `https://mchammer2023-create:${TOKEN}@github.com/mchammer2023-create/mine-os.git` without logging the URL or token.
3. **Verification Before Commit:**
   - Run `bash -n` on every `.sh` file before committing.
   - Validate all `.json` files with `python -m json.tool` (or `python3 -m json.tool`).
   - Update `PLAN.md` checkboxes `[ ]` -> `[x]` after each completed phase and commit/push immediately.
4. **Cloud Build Target:** All ISO assembly runs in `.github/workflows/build-iso.yml` on `ubuntu-24.04` runners using `debootstrap`, `mksquashfs`, and `xorriso`, publishing `mineos-24.04-amd64.iso` and `SHA256SUMS.txt` via `softprops/action-gh-release@v2`.

## Complete Feature & Package Specification
- **Base OS & Memory:** Ubuntu 24.04 LTS (`noble`), `xfce4`, `xfce4-goodies`, `lightdm`, `lightdm-gtk-greeter`, `calamares`, `calamares-settings-ubuntu`, `network-manager`, `zram-config`, `earlyoom`, `flatpak`, `pipewire`, `pipewire-pulse`, `mesa-utils`, `libgl1-mesa-dri`, `openjdk-21-jre`, `zenity`, `curl`, `ca-certificates`.
- **Boot & Installer:** `Lxtharia/minegrub-theme` GRUB theme, `nikp123/minecraft-plymouth-theme` boot splash, and custom Minecraft QML/CSS Calamares installer with 5 kid-friendly slides.
- **Desktop Immersion:** LightDM panorama greeter + 6 square character avatars (`Steve`, `Alex`, `Creeper`, `Fox`, `Axolotl`, `Bee`), 9-slot centered bottom hotbar panel (`Modrinth`, `Bedrock`, `Prism`, `YouTube Kids`, `Brave`, `Tux Paint`, `GCompris`, `LibreOffice Writer`, `Files`), Inventory Chest Whisker menu (`Play`, `Explore 6-8`, `Build & Code 9-12`, `Create & Office`, `Web`), Day/Sunset/Night wallpaper systemd user timer, and Minecraft UI sound theme mapping.
- **Minecraft Suite:** Flathub `com.modrinth.ModrinthApp`, `org.prismlauncher.PrismLauncher`, and `io.mrarm.mcpelauncher`, plus pre-seeded Fabric + Sodium + Lithium + FerriteCore FPS profile in `/etc/skel`, auto Java RAM cap (`2048M` on <=4 GB RAM, `3584M` on <=8 GB RAM), and First-Boot Account Wizard.
- **Web & `sudo`-Locked Kid Guardrails:** Official `brave-browser` apt repository, `root`-owned `/etc/brave/policies/managed/mineos-kids.json` (`ForceYouTubeRestrict: 2`, `ForceGoogleSafeSearch: true`, disabling Brave Wallet, Rewards, Tor, and AI Chat), curated kid bookmarks, standalone YouTube Kids launcher (`brave-browser --app=https://www.youtubekids.com`), locked CleanBrowsing Family DNS (`185.228.168.168`, `185.228.169.168`) in `/etc/NetworkManager/conf.d/99-mineos-dns.conf`, and `sudo mineos-timer <mins>` Creeper Bedtime lock helper.
- **Office & Age-Tiered Education (Ages 6–12):** `libreoffice-writer`, `libreoffice-calc`, `libreoffice-impress`, `gcompris-qt`, `tuxpaint`, `tuxmath`, `tuxtype`, `kturtle`, `stellarium`, `marble`, `kalzium`, and Flathub `org.turbowarp.TurboWarp`.

## Repository Architecture
- `PLAN.md` — Stateful 8-phase execution tracker (Phase 0 to Phase 7)
- `config/` — `packages-base.list`, `packages-edu-office.list`, `flatpaks.list`
- `branding/grub-minegrub/` — `Lxtharia/minegrub-theme` installer script
- `branding/plymouth-minecraft/` — `nikp123/minecraft-plymouth-theme` installer script
- `branding/calamares/` — Minecraft QML/CSS installer theme + 5 kid-friendly slides
- `branding/xfce-desktop/` — Hotbar panel XML, pixel GTK/icon themes, Day/Sunset/Night wallpaper timer, LightDM greeter + 6 avatars, UI sounds
- `chroot-hooks/` — `01-install-brave.sh`, `02-install-edu-office.sh`, `03-install-minecraft.sh`, `04-setup-kids-guardrails.sh`, `05-apply-branding.sh`
- `scripts/` — `build-iso.sh`, `mineos-firstboot-wizard.sh`, `mineos-timer`, `mineos-java-ram.sh`
- `.github/workflows/build-iso.yml` — Automated ISO builder + GitHub Release uploader
