#!/bin/bash
# networkctl.sh scan|toggle - Wi-Fi lists for the eww popup
#   wifi_known:     every saved network ("Known"): connected first, then in range by
#                   signal, then the ones out of range (shown dimmed, "Not in range")
#   wifi_available: networks in range that were never used ("Available"), by signal
# nmcli lists every access point, so one network can appear several times
# (2.4 and 5 GHz, mesh units): keep one entry per name, with the strongest signal.
# Each entry carries "id" = the network name in hex, so names with quotes,
# spaces or other symbols reach connect_wifi.sh unchanged.

scan_wifi() {
  declare -A best secure connected saved

  # saved Wi-Fi profiles -> their network names
  while IFS=: read -r name type; do
    [ "$type" = "802-11-wireless" ] || continue
    ssid=$(nmcli -g 802-11-wireless.ssid connection show "$name" 2>/dev/null)
    [ -n "$ssid" ] && saved["$ssid"]=1
  done < <(nmcli -t -f NAME,TYPE connection show)

  # SSID last: it is the only field that can contain ':' (escaped as '\:' by nmcli -t)
  while IFS= read -r line; do
    inuse=${line%%:*}; rest=${line#*:}
    signal=${rest%%:*}; rest=${rest#*:}
    security=${rest%%:*}; ssid=${rest#*:}
    ssid=${ssid//\\:/:}
    ssid=${ssid//\\\\/\\}
    [ -z "$ssid" ] && continue

    if [ -z "${best[$ssid]}" ] || [ "$signal" -gt "${best[$ssid]}" ]; then
      best["$ssid"]=$signal
      if [ -n "$security" ] && [ "$security" != "--" ]; then secure["$ssid"]=true; else secure["$ssid"]=false; fi
    fi
    [ "$inuse" = "*" ] && connected["$ssid"]=1
  done < <(nmcli -t -f IN-USE,SIGNAL,SECURITY,SSID dev wifi)

  ROWS=""
  add_row() { # section rank ssid icon secure connected saved inrange
    local name=${3//\\/\\\\}
    name=${name//\"/\\\"}
    local id
    id=$(printf '%s' "$3" | od -An -tx1 -v | tr -d ' \n')
    ROWS+="$1	$2	{\"id\":\"$id\",\"ssid\":\"$name\",\"icon\":\"$4\",\"secure\":$5,\"connected\":$6,\"saved\":$7,\"inrange\":$8}"$'\n'
  }

  # networks in range
  for ssid in "${!best[@]}"; do
    sig=${best[$ssid]}
    if [ "$sig" -lt 25 ]; then icon="󰤟"
    elif [ "$sig" -lt 50 ]; then icon="󰤢"
    elif [ "$sig" -lt 75 ]; then icon="󰤥"
    else icon="󰤨"; fi

    is_conn=false; rank=$((100 + sig))
    [ -n "${connected[$ssid]}" ] && is_conn=true && rank=$((1000 + sig))
    if [ -n "${saved[$ssid]}" ]; then
      add_row known "$rank" "$ssid" "$icon" "${secure[$ssid]}" "$is_conn" true true
    else
      add_row available "$rank" "$ssid" "$icon" "${secure[$ssid]}" "$is_conn" false true
    fi
  done

  # saved networks that are out of range: listed last in "Known"
  for ssid in "${!saved[@]}"; do
    [ -n "${best[$ssid]}" ] && continue
    add_row known 0 "$ssid" "󰤯" false false true false
  done

  section_json() {
    printf '%s' "$ROWS" | awk -F '\t' -v s="$1" '$1 == s' |
      sort -t "$(printf '\t')" -k2,2nr | cut -f3- | paste -sd ','
  }

  eww update wifi_known="[$(section_json known)]" wifi_available="[$(section_json available)]"
}

toggle_wifi() {
  ~/.config/eww/corner/scripts/popup_open.sh wifi_popup
  scan_wifi &
}

case "$1" in
scan) scan_wifi ;;
toggle) toggle_wifi ;;
esac
