#!/bin/bash
# logout.sh [logout|poweroff|reboot]
# Stops the background daemons first, then lets hyprshutdown close your apps and exit Hyprland.
# The daemons have no windows to close, so hyprshutdown would otherwise sit waiting on them.
# None of them holds unsaved work (cliphist history and the wallpaper cache are already on disk).

pkill -x hypridle
pkill -f "wl-paste --watch cliphist"
eww kill 2>/dev/null
pkill -x dunst
pkill -x awww-daemon
pkill -f power-auto.sh

case "${1:-logout}" in
poweroff) exec hyprshutdown -t "Shutting down..." -p "systemctl poweroff" ;;
reboot) exec hyprshutdown -t "Restarting..." -p "systemctl reboot" ;;
*) exec hyprshutdown -t "Logging out..." ;;
esac
