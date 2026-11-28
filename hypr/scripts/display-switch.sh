#!/bin/bash
# display-switch.sh - run by Hyprland when a monitor is plugged in or out.
# 1. hyprctl reload: hyprland.lua turns the laptop screen off while docked, on otherwise
# 2. reopen the eww bar and power menu so they size themselves to the screen in use
# 3. restore the wallpaper on the new screen
#
# Only one copy runs at a time (flock); the reload itself adds/removes screens and fires this
# script again, and those extra runs exit right away. Because a real plug/unplug can also arrive
# while a run is busy (the LG can drop its link and come back within seconds), each run finishes
# by checking that the screens match reality, and repeats the reload if they don't.

# Hyprland reports every screen as "added" when it starts. The autostart
# already opens the bar then, so ignore events in Hyprland's first 20 seconds.
HYPR_UPTIME=$(ps -o etimes= -C Hyprland | head -1 | tr -d ' ')
[ "${HYPR_UPTIME:-0}" -lt 20 ] && exit 0

exec 9>"${XDG_RUNTIME_DIR:-/tmp}/display-switch.lock"
flock -n 9 || exit 0

# docked = a monitor on the NVIDIA ports (same test as nvidia_display_connected in hyprland.lua)
docked() {
  local card
  card=$(readlink -f /dev/dri/nvidia-dgpu 2>/dev/null)
  card=${card##*/}
  [ -n "$card" ] && grep -qsx connected /sys/class/drm/"$card"-{DP-1,HDMI-A-1}/status
}

# the screens Hyprland is using match the docked state
screens_ok() {
  local mons
  mons=$(hyprctl monitors -j | jq -r '.[].name')
  if docked; then
    ! grep -qx eDP-1 <<<"$mons" && [ -n "$mons" ]
  else
    [ "$mons" = "eDP-1" ]
  fi
}

for _ in 1 2 3 4 5; do
  sleep 1
  hyprctl reload >/dev/null
  sleep 2
  screens_ok && break
done

eww close bar window_power 2>/dev/null
eww open-many bar window_power
awww restore 2>/dev/null

# hold the lock a moment longer so events caused by the reload are ignored
sleep 2
