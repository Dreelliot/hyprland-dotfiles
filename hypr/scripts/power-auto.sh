#!/bin/bash
# power-auto.sh - follow the charger (started once by Hyprland, see the autostart in hyprland.lua):
#   charger:  balanced profile,    laptop screen 144 Hz
#   battery:  power-saver profile, laptop screen 60 Hz
# hyprland.lua picks the refresh rate itself (on_ac), so a reload is all the screen needs.
# Listens to udev power_supply events; nothing is polled.

exec 9>"${XDG_RUNTIME_DIR:-/tmp}/power-auto.lock"
flock -n 9 || exit 0 # already running

AC=/sys/class/power_supply/ADP1/online
last=$(cat "$AC")

apply() {
  if [ "$1" = 1 ]; then
    powerprofilesctl set balanced
  else
    powerprofilesctl set power-saver
  fi
  # docked, the laptop screen is off and the LG keeps its rate: nothing to reload
  if hyprctl monitors -j | jq -e '.[] | select(.name == "eDP-1")' >/dev/null; then
    hyprctl reload >/dev/null
  fi
  eww update power_profile="$(powerprofilesctl get)" 2>/dev/null
}

# at login the config already chose the refresh rate; only the profile needs setting
if [ "$last" = 1 ]; then powerprofilesctl set balanced; else powerprofilesctl set power-saver; fi

udevadm monitor --udev --subsystem-match=power_supply 2>/dev/null |
  while read -r line; do
    case "$line" in
    UDEV*change*)
      sleep 0.5 # the charger and battery report together; let both settle
      now=$(cat "$AC")
      if [ "$now" != "$last" ]; then
        last=$now
        apply "$now"
      fi
      ;;
    esac
  done
