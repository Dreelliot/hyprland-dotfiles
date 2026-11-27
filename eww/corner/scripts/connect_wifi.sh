#!/bin/bash
# connect_wifi.sh HEXID [forget] - click actions for a network in the Wi-Fi popup
# HEXID is the network name in hex (from networkctl.sh), decoded here.
#   connected      -> disconnect
#   known (saved)  -> connect with the saved profile, no password prompt
#   new, secured   -> ask for the password (rofi + password.rasi), then connect
#   new, open      -> connect
#   forget         -> delete the saved profile (and its password)
# Autoconnect: after every successful connect, that network becomes the only saved
# network with autoconnect on. Others connect only when clicked.
# A new connection that fails (e.g. wrong password) is removed again,
# so it does not show up as "known" with a bad password.

HEXID="$1"
ACTION="$2"
[[ "$HEXID" =~ ^([0-9a-f]{2})+$ ]] || exit 1
SSID=$(printf "$(echo "$HEXID" | sed 's/../\\x&/g')")

refresh() {
  eww update forget_pending=""
  ~/.config/eww/panel/scripts/networkctl.sh scan
}

# all saved Wi-Fi profiles, as "name<TAB>ssid" lines
wifi_profiles() {
  while IFS=: read -r name type; do
    [ "$type" = "802-11-wireless" ] || continue
    printf '%s\t%s\n' "$name" "$(nmcli -g 802-11-wireless.ssid connection show "$name" 2>/dev/null)"
  done < <(nmcli -t -f NAME,TYPE connection show)
}

profile_for() { # SSID -> profile name
  wifi_profiles | awk -F '\t' -v s="$1" '$2 == s {print $1; exit}'
}

# only this profile autoconnects; every other saved Wi-Fi profile does not
only_autoconnect() {
  wifi_profiles | while IFS=$'\t' read -r name _; do
    if [ "$name" = "$1" ]; then
      nmcli connection modify "$name" connection.autoconnect yes
    else
      nmcli connection modify "$name" connection.autoconnect no
    fi
  done
}

PROFILE=$(profile_for "$SSID")

if [ "$ACTION" = "forget" ]; then
  if [ -n "$PROFILE" ] && nmcli connection delete id "$PROFILE" >/dev/null 2>&1; then
    notify-send -a Wi-Fi "Forgot network" "$SSID"
  else
    notify-send -a Wi-Fi "Could not forget" "$SSID"
  fi
  refresh
  exit 0
fi

ACTIVE_SSID=$(nmcli -t -f IN-USE,SSID dev wifi | awk -F: '$1 == "*" {sub(/^\*:/, ""); gsub(/\\:/, ":"); print; exit}')

if [ "$SSID" = "$ACTIVE_SSID" ] && [ -n "$PROFILE" ]; then
  nmcli connection down id "$PROFILE" >/dev/null 2>&1 &&
    notify-send -a Wi-Fi "Disconnected" "$SSID"
  refresh
  exit 0
fi

if [ -n "$PROFILE" ]; then
  notify-send -a Wi-Fi "Connecting..." "$SSID"
  if nmcli connection up id "$PROFILE" >/dev/null 2>&1; then
    only_autoconnect "$PROFILE"
    notify-send -a Wi-Fi "Connected" "$SSID"
  else
    notify-send -a Wi-Fi "Connection failed" "$SSID: out of range?"
  fi
  refresh
  exit 0
fi

SECURITY=$(nmcli -t -f SSID,SECURITY dev wifi | awk -F: -v s="$SSID" '{n=$0; sub(/:[^:]*$/, "", n); gsub(/\\:/, ":", n); if (n == s) {print $NF; exit}}')

if [ -n "$SECURITY" ] && [ "$SECURITY" != "--" ]; then
  eww close wifi_popup
  PASSWORD=$(rofi -dmenu -password -p "$SSID" -theme ~/.config/rofi/password.rasi)
  [ -z "$PASSWORD" ] && exit 0
  notify-send -a Wi-Fi "Connecting..." "$SSID"
  nmcli device wifi connect "$SSID" password "$PASSWORD" >/dev/null 2>&1
  RESULT=$?
else
  notify-send -a Wi-Fi "Connecting..." "$SSID"
  nmcli device wifi connect "$SSID" >/dev/null 2>&1
  RESULT=$?
fi

if [ "$RESULT" -eq 0 ]; then
  only_autoconnect "$(profile_for "$SSID")"
  notify-send -a Wi-Fi "Connected" "$SSID"
else
  # remove the profile nmcli created for the failed attempt
  nmcli connection delete id "$SSID" >/dev/null 2>&1
  notify-send -a Wi-Fi "Connection failed" "$SSID: wrong password or out of range"
fi
refresh
