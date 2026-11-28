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
pkill -f "udevadm monitor --udev --subsystem-match=power_supply" # power-auto's listener

# bring the NVIDIA GPU back (if gpu-power switched it off), so the next login can see the
# LG monitor and choose docked or laptop mode; then put the login screen (ly) on the screen
# in use (the monitor may have been plugged in or out since boot).
# In the background (setsid: it survives the session ending), while hyprshutdown closes the
# apps: the GPU takes 1-2 s to come back, and nothing has to wait for it.
setsid sh -c 'sudo -n /usr/local/bin/gpu-power on; sudo -n /usr/local/bin/console-to-monitor' \
  >/dev/null 2>&1 </dev/null &

case "${1:-logout}" in
poweroff) exec hyprshutdown -t "Shutting down..." -p "systemctl poweroff" ;;
reboot) exec hyprshutdown -t "Restarting..." -p "systemctl reboot" ;;
*) exec hyprshutdown -t "Logging out..." ;;
esac
