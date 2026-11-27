#!/bin/bash
# battery_listen.sh - battery state for the bar, updated only when upower reports a change
# (percentage, charging status, charger plugged in or out).
# battery.sh itself is unchanged and still sends the low / critical / full notifications.

STATUS=~/.config/eww/bar/scripts/battery.sh

bash "$STATUS"

upower --monitor | while read -r _; do
  bash "$STATUS"
done
