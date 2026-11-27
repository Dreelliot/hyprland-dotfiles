#!/bin/bash
# panel.sh [open|close|toggle] - quick-settings panel
# open:  invisible click-catcher behind the panel, then the panel, then Esc mode
# close: both windows, and back to normal keybinds

open_panel() {
  # panel and mixer never show together
  pgrep -x pavucontrol >/dev/null && ~/.config/eww/bar/scripts/mixer.sh close
  eww update panel_open=true
  eww open panel_closer
  eww open window_panel
  hyprctl dispatch 'hl.dsp.submap("panel")' >/dev/null
}

close_panel() {
  # close only what is open (eww close fails on windows that are not open)
  for w in wifi_popup bluetooth_popup window_panel panel_closer; do
    eww active-windows | grep -q "^$w:" && eww close "$w"
  done
  hyprctl dispatch 'hl.dsp.submap("reset")' >/dev/null
  eww update panel_open=false
}

case "${1:-toggle}" in
open) open_panel ;;
close) close_panel ;;
*)
  if eww active-windows | grep -q "^window_panel:"; then
    close_panel
  else
    open_panel
  fi
  ;;
esac
