#!/bin/bash
# connect_bluetooth.sh MAC [forget] - click actions for a device in the Bluetooth popup
#   connected       -> disconnect
#   paired          -> connect
#   not yet paired  -> pair, trust (so it reconnects later), connect
#   forget          -> unpair and remove the device
# Pairing here works for devices that need no PIN (most headphones, mice, speakers).
# Devices that show a PIN (keyboards, phones): pair once in a terminal with bluetoothctl.

MAC="$1"
ACTION="$2"
[[ "$MAC" =~ ^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$ ]] || exit 1

INFO=$(bluetoothctl info "$MAC")
NAME=$(echo "$INFO" | awk -F ': ' '/^\s*Name:/ {print $2; exit}')
NAME=${NAME:-$MAC}

refresh() {
  eww update forget_pending=""
  ~/.config/eww/panel/scripts/bluetoothctl.sh list
}

if [ "$ACTION" = "forget" ]; then
  if bluetoothctl remove "$MAC" >/dev/null 2>&1; then
    notify-send -a Bluetooth "Forgot device" "$NAME"
  else
    notify-send -a Bluetooth "Could not forget" "$NAME"
  fi
  refresh
  exit 0
fi

if echo "$INFO" | grep -q "Connected: yes"; then
  bluetoothctl disconnect "$MAC" >/dev/null 2>&1 &&
    notify-send -a Bluetooth "Disconnected" "$NAME"
else
  if ! echo "$INFO" | grep -q "Paired: yes"; then
    notify-send -a Bluetooth "Pairing..." "$NAME"
    if ! bluetoothctl pair "$MAC" >/dev/null 2>&1; then
      notify-send -a Bluetooth "Pairing failed" "$NAME: if it needs a PIN, pair it in a terminal with bluetoothctl"
      refresh
      exit 1
    fi
    bluetoothctl trust "$MAC" >/dev/null 2>&1
  fi

  if bluetoothctl connect "$MAC" >/dev/null 2>&1; then
    notify-send -a Bluetooth "Connected" "$NAME"
  else
    notify-send -a Bluetooth "Connection failed" "$NAME"
  fi
fi

refresh
