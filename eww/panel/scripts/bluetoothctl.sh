#!/bin/bash
# bluetoothctl.sh scan|toggle - Bluetooth lists for the eww popup
#   bt_paired: paired devices ("My devices"), connected first
#   bt_nearby: unpaired devices found by the scan ("Nearby")
# Scans for up to 10 s while the popup is open and refreshes every 2 s, so devices
# appear as they are found. Nameless devices (bluez shows them as "AA-BB-CC-...") are hidden.

list_devices() {
  CONNECTED=$(bluetoothctl devices Connected | awk '{print $2}')
  PAIRED=$(bluetoothctl devices Paired | awk '{print $2}')

  # one line per device: section <tab> rank <tab> json
  ROWS=$(
    bluetoothctl devices |
      awk -v connected="$CONNECTED" -v paired="$PAIRED" '
      BEGIN {
        n = split(connected, c, "\n"); for (i = 1; i <= n; i++) is_conn[c[i]] = 1
        n = split(paired, p, "\n");    for (i = 1; i <= n; i++) is_paired[p[i]] = 1
      }
      $1 == "Device" {
        mac = $2
        name = $0
        sub(/^Device [^ ]+ /, "", name)
        if (name ~ /^([0-9A-Fa-f][0-9A-Fa-f]-){5}[0-9A-Fa-f][0-9A-Fa-f]$/) next

        gsub(/\\/, "\\\\", name)
        gsub(/"/, "\\\"", name)

        conn = (mac in is_conn) ? "true" : "false"
        icon = (mac in is_conn) ? "󰂱" : "󰂯"
        section = (mac in is_paired) ? "paired" : "nearby"
        rank = (mac in is_conn) ? 1 : 0
        printf "%s\t%d\t{\"mac\":\"%s\",\"name\":\"%s\",\"icon\":\"%s\",\"connected\":%s,\"paired\":%s}\n", \
          section, rank, mac, name, icon, conn, (mac in is_paired) ? "true" : "false"
      }'
  )

  section_json() {
    echo "$ROWS" | awk -F '\t' -v s="$1" '$1 == s' |
      sort -t "$(printf '\t')" -k2,2nr -s | cut -f3- | paste -sd ','
  }

  eww update bt_paired="[$(section_json paired)]" bt_nearby="[$(section_json nearby)]"
}

popup_open() {
  eww active-windows | grep -q "^bluetooth_popup:"
}

scan_bluetooth() {
  list_devices

  bluetoothctl --timeout 10 scan on >/dev/null 2>&1 &
  SCAN_PID=$!

  for _ in 1 2 3 4 5; do
    sleep 2
    popup_open || break
    list_devices
  done

  kill "$SCAN_PID" 2>/dev/null
}

toggle_bluetooth() {
  ~/.config/eww/corner/scripts/popup_open.sh bluetooth_popup
  scan_bluetooth &
}

case "$1" in
scan) scan_bluetooth ;;
list) list_devices ;;
toggle) toggle_bluetooth ;;
esac
