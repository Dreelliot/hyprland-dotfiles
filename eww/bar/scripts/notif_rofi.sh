#!/bin/bash
# notif_rofi.sh - rofi script mode for the notification center (started by notifications.sh).
# rofi runs this to get the rows, and again with ROFI_RETV=1 when a row is clicked:
#   "Clear all" row -> delete every notification
#   any other row   -> delete that notification (its dunst id is in ROFI_INFO)
# The list then redraws and rofi stays open.

if [ "${ROFI_RETV:-0}" = 1 ]; then
  if [ "$ROFI_INFO" = "clear" ]; then
    dunstctl history-clear
  elif [[ "$ROFI_INFO" =~ ^[0-9]+$ ]]; then
    dunstctl history-rm "$ROFI_INFO"
  fi
fi

COUNT=$(dunstctl count history)

printf '\0prompt\x1fNotifications\n'
printf '\0markup-rows\x1ftrue\n'
printf '\0no-custom\x1ftrue\n'
printf '\0keep-selection\x1ftrue\n'

if [ "${COUNT:-0}" -eq 0 ]; then
  printf '\0message\x1fNo notifications\n'
  exit 0
fi

printf '\0message\x1fClick a notification to dismiss it\n'
printf '\0active\x1f0\n'
printf 'Clear all\0info\x1fclear\n'

# dunst timestamps are microseconds since boot, like /proc/uptime
NOW_US=$(awk '{printf "%d", $1 * 1000000}' /proc/uptime)

dunstctl history | jq -r --argjson now "$NOW_US" '
  def esc: gsub("&"; "&amp;") | gsub("<"; "&lt;") | gsub(">"; "&gt;");
  def plain: gsub("<[^>]*>"; "") | gsub("\n"; " ");
  def age: ((($now - .timestamp.data) / 1000000) | floor) as $s
    | if $s < 60 then "now"
      elif $s < 3600 then "\($s / 60 | floor)m"
      elif $s < 86400 then "\($s / 3600 | floor)h"
      else "\($s / 86400 | floor)d" end;
  .data[0][]
  | "<span alpha=\"50%\">\(age)</span>  <b>\(.summary.data | plain | esc)</b>  <span alpha=\"60%\">\(.body.data | plain | esc)</span>"
    + "\u0000info\u001f\(.id.data)"
    + (if (.icon_path.data // "") != "" then "\u001ficon\u001f\(.icon_path.data)" else "" end)'
