#!/bin/bash
# display-switch.sh - run by Hyprland when a monitor is plugged in or out.
# 1. hyprctl reload: hyprland.lua turns the laptop screen off while docked, on otherwise
# 2. reopen the eww bar and power menu so they size themselves to the screen in use
# 3. restore the wallpaper on the new screen
# The reload itself adds/removes screens and fires this script again;
# the lock (flock) makes those repeat runs exit right away.

# Hyprland reports every screen as "added" when it starts. The autostart
# already opens the bar then, so ignore events in Hyprland's first 20 seconds.
HYPR_UPTIME=$(ps -o etimes= -C Hyprland | head -1 | tr -d ' ')
[ "${HYPR_UPTIME:-0}" -lt 20 ] && exit 0

exec 9>"${XDG_RUNTIME_DIR:-/tmp}/display-switch.lock"
flock -n 9 || exit 0

sleep 1
hyprctl reload >/dev/null
sleep 2
eww close bar window_power 2>/dev/null
eww open-many bar window_power
awww restore 2>/dev/null

# hold the lock a moment longer so events caused by the reload are ignored
sleep 2
