#!/bin/bash
# caffeine.sh status|toggle - keep the screen awake (no dim, lock, screen off or suspend).
# Holds a systemd "idle" inhibitor, which hypridle respects. Off again after a reboot.

running() { pgrep -f -- "--who=caffeine" >/dev/null; }

case "$1" in
toggle)
  if running; then
    pkill -f -- "--who=caffeine"
    notify-send -a "Caffeine" "Caffeine off" "The screen dims and locks as usual"
  else
    setsid systemd-inhibit --what=idle --who=caffeine --why="Caffeine (dashboard)" \
      sleep infinity >/dev/null 2>&1 &
    notify-send -a "Caffeine" "Caffeine on" "The screen stays awake"
  fi
  sleep 0.2
  ;;
esac
running && echo true || echo false
