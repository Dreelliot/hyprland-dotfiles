#!/bin/bash
# toggle_popup.sh wifi|bluetooth
# Opens one list popup and closes the other, since both sit at the same spot.
# Clicking the same arrow again closes its popup.

POPUP="$1"
case "$POPUP" in
wifi) OTHER="bluetooth" ;;
bluetooth) OTHER="wifi" ;;
*) exit 1 ;;
esac

eww update forget_pending=""
ACTIVE=$(eww active-windows)

if echo "$ACTIVE" | grep -q "^${POPUP}_popup:"; then
  eww close "${POPUP}_popup"
  exit 0
fi

if echo "$ACTIVE" | grep -q "^${OTHER}_popup:"; then
  eww close "${OTHER}_popup"
fi

case "$POPUP" in
wifi) ~/.config/eww/panel/scripts/networkctl.sh toggle ;;
bluetooth) ~/.config/eww/panel/scripts/bluetoothctl.sh toggle ;;
esac
