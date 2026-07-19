#!/usr/bin/env bash
# =============================================================================
# Random Wallpaper Switcher
# =============================================================================
# Cycles through wallpapers in ~/Pictures/Wallpapers
# Bind this in hyprland.conf:
#   bind = $mainMod CTRL, W, exec, ~/.config/hypr/scripts/random-wallpaper.sh
# =============================================================================

WALLPAPER_DIR="$HOME/Pictures/Wallpapers"

# Exit if no wallpapers exist
if [[ ! -d "$WALLPAPER_DIR" ]] || [[ -z "$(ls -A "$WALLPAPER_DIR")" ]]; then
    notify-send "No wallpapers found in $WALLPAPER_DIR"
    exit 1
fi

# Pick a random image file
WALLPAPER=$(find "$WALLPAPER_DIR" -maxdepth 1 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.gif' \) | shuf -n 1)

if [[ -z "$WALLPAPER" ]]; then
    notify-send "No image files found in $WALLPAPER_DIR"
    exit 1
fi

# Apply with hyprpaper
hyprctl hyprpaper unload all
hyprctl hyprpaper preload "$WALLPAPER"
hyprctl hyprpaper wallpaper ",$WALLPAPER"

# Also update hyprlock background
# Update this in hyprlock.conf if you want dynamic lock screen wallpapers

# Notify
notify-send -i "$WALLPAPER" "Wallpaper Changed" "$(basename "$WALLPAPER")"
