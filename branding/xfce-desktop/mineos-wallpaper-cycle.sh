#!/bin/bash
# MineOS Day/Sunset/Night wallpaper cycler
# Runs as systemd user timer

WALLPAPER_DIR="/usr/share/backgrounds/mineos"
XFCE_CONF_DIR="${HOME}/.config/xfce4/xfconf/xfce-perchannel-xml"

get_current_hour() {
    date +%H
}

set_wallpaper() {
    local image="$1"
    xfconf-query -c xfce4-desktop -p /backdrop/screen0/monitor0/workspace0/last-image -s "${WALLPAPER_DIR}/${image}" 2>/dev/null || true
    xfconf-query -c xfce4-desktop -p /backdrop/screen0/monitor0/workspace1/last-image -s "${WALLPAPER_DIR}/${image}" 2>/dev/null || true
}

main() {
    local hour=$(get_current_hour)
    local wallpaper=""

    # Day: 6:00 - 17:59
    # Sunset: 18:00 - 19:59
    # Night: 20:00 - 5:59
    if [ "$hour" -ge 6 ] && [ "$hour" -lt 18 ]; then
        wallpaper="day.png"
    elif [ "$hour" -ge 18 ] && [ "$hour" -lt 20 ]; then
        wallpaper="sunset.png"
    else
        wallpaper="night.png"
    fi

    set_wallpaper "$wallpaper"
}

main "$@"