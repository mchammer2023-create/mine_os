#!/bin/bash
# mineos-firstboot-wizard.sh - Graphical welcome wizard for first login
# Runs via autostart .desktop entry on first user login

set -euo pipefail

FLAG_FILE="${HOME}/.config/mineos-firstboot-done"
WIZARD_TITLE="⛏ Welcome to MineOS!"

# Check if already run
if [ -f "$FLAG_FILE" ]; then
    exit 0
fi

# Create config directory
mkdir -p "$(dirname "$FLAG_FILE")"

# Helper: show Zenity dialog
zenity_info() {
    zenity --info --title="$WIZARD_TITLE" --text="$1" --width=500 --height=300 2>/dev/null || true
}

zenity_question() {
    zenity --question --title="$WIZARD_TITLE" --text="$1" --width=500 --height=200 2>/dev/null
}

zenity_entry() {
    zenity --entry --title="$WIZARD_TITLE" --text="$1" --width=500 2>/dev/null || echo ""
}

# Slide 1: Welcome
zenity_info "Welcome to MineOS! 🎮\n\nA Minecraft-themed Linux made just for kids.\n\nLet's get you set up in a few quick steps!"

# Slide 2: Minecraft Java Account (Microsoft)
zenity_info "📦 Minecraft Java Edition\n\nTo play Java Edition with mods:\n1. Open <b>Prism Launcher</b> from the hotbar\n2. Click <b>Accounts</b> → <b>Add Microsoft</b>\n3. Sign in with your Microsoft account\n\n<b>Fabric + Sodium + Lithium + FerriteCore</b> FPS profile is pre-installed!"

# Ask if they want to open Prism now
if zenity_question "Would you like to open Prism Launcher now to sign in?"; then
    flatpak run org.prismlauncher.PrismLauncher &
    sleep 2
fi

# Slide 3: Minecraft Bedrock (Google Play)
zenity_info "📱 Minecraft Bedrock Edition\n\nTo play Bedrock:\n1. Open <b>Minecraft Bedrock</b> from the hotbar\n2. Sign in with your <b>Google Play</b> account\n3. Download Minecraft from the Play Store in the launcher"

if zenity_question "Would you like to open Minecraft Bedrock launcher now?"; then
    flatpak run io.mrarm.mcpelauncher &
    sleep 2
fi

# Slide 4: Modrinth for Mods
zenity_info "🧱 Modrinth App\n\nBrowse and install mods, shaders, and modpacks easily:\n1. Open <b>Modrinth</b> from the hotbar\n2. Browse <b>Fabric</b> mods for best performance\n3. Click <b>Install</b> → opens in Prism Launcher automatically"

# Slide 5: Kid Guardrails (for parents)
zenity_info "🛡️ Parent Guardrails\n\n<b>Already active:</b>\n✅ YouTube Kids only (no regular YouTube)\n✅ Google SafeSearch locked ON\n✅ CleanBrowsing Family DNS (blocks adult content)\n✅ Brave Wallet, Rewards, Tor, AI Chat disabled\n\n<b>Bedtime timer:</b> Run <code>sudo mineos-timer <minutes></code> to set a Creeper bedtime lock!"

# Slide 6: Educational Tools
zenity_info "🎨 Learning & Creativity\n\n<b>Ages 6-8 (Explore):</b> GCompris, Tux Paint, Tux Math, Tux Type, Stellarium\n<b>Ages 9-12 (Build & Code):</b> KTurtle, TurboWarp (Scratch), Prism Launcher\n<b>Create & Office:</b> LibreOffice Writer/Calc/Impress, Tux Paint\n\nAll organized in the <b>Inventory Chest</b> menu (bottom-left)!"

# Mark first boot as done
touch "$FLAG_FILE"

zenity_info "🎉 All set! Have fun exploring MineOS!\n\n<b>Hotbar (bottom):</b> Quick access to games & apps\n<b>Inventory Chest (bottom-left):</b> All apps by age group\n<b>Day/Night:</b> Wallpaper changes with real time\n\n<small>This wizard won't show again. Run <code>rm ~/.config/mineos-firstboot-done</code> to replay.</small>"

exit 0