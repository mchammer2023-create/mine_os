#!/bin/bash
# MineOS Day/Sunset/Night wallpaper cycler
# Runs as systemd user timer

set -euo pipefail

WALLPAPER_DIR="/usr/share/backgrounds/mineos"
CURRENT_LINK="$HOME/.config/mineos/current-wallpaper"

# Wallpaper files (to be created)
DAY_WP="$WALLPAPER_DIR/day.png"
SUNSET_WP="$WALLPAPER_DIR/sunset.png"
NIGHT_WP="$WALLPAPER_DIR/night.png"

mkdir -p "$(dirname "$CURRENT_LINK")"

# Get current hour (0-23)
HOUR=$(date +%H)

# Determine wallpaper based on time
# Day: 6:00-17:59, Sunset: 18:00-19:59, Night: 20:00-5:59
if [ "$HOUR" -ge 6 ] && [ "$HOUR" -lt 18 ]; then
    WALLPAPER="$DAY_WP"
    MODE="day"
elif [ "$HOUR" -ge 18 ] && [ "$HOUR" -lt 20 ]; then
    WALLPAPER="$SUNSET_WP"
    MODE="sunset"
else
    WALLPAPER="$NIGHT_WP"
    MODE="night"
fi

# Update symlink
ln -sf "$WALLPAPER" "$CURRENT_LINK"

# Apply to XFCE desktop (all monitors)
xfconf-query -c xfce4-desktop -p /backdrop/screen0/monitor0/workspace0/last-image -s "$WALLPAPER" 2>/dev/null || true
xfconf-query -c xfce4-desktop -p /backdrop/screen0/monitor0/workspace1/last-image -s "$WALLPAPER" 2>/dev/null || true

# Also set for any additional monitors
for i in 1 2 3; do
    xfconf-query -c xfce4-desktop -p "/backdrop/screen0/monitor${i}/workspace0/last-image" -s "$WALLPAPER" 2>/dev/null || true
done

logger -t mineos-wallpaper "Switched to $MODE wallpaper"