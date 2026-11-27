#!/bin/bash
# powermode.sh - cycle the power profile: power-saver -> balanced -> performance -> power-saver
# Updates the panel tile right away and shows a notification.

case "$(powerprofilesctl get)" in
power-saver) NEXT=balanced; NAME="Balanced" ;;
balanced) NEXT=performance; NAME="Performance" ;;
*) NEXT=power-saver; NAME="Power saver" ;;
esac

if powerprofilesctl set "$NEXT"; then
  eww update power_profile="$NEXT"
  notify-send -a "Power" "Power mode" "$NAME"
else
  notify-send -a "Power" "Could not change power mode" "$NAME"
fi
