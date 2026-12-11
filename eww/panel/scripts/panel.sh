#!/bin/bash
# panel.sh [open|close|toggle] - quick-settings panel
# open:  invisible click-catcher behind the panel, then the panel, then Esc mode
# close: both windows, and back to normal keybinds

# one panel/dashboard command at a time (two at once can leave the invisible closer behind).
# Nested calls (dashboard.sh closing the panel) inherit the lock instead of waiting on it.
if [ -z "$EWW_UI_LOCKED" ]; then
  exec 9>"$XDG_RUNTIME_DIR/eww-ui.lock"
  flock -w 3 9 || exit 1
  export EWW_UI_LOCKED=1
fi

# eww commands never keep the lock: if one has to start a daemon, that daemon
# would hold fd 9 forever and every later panel/dashboard command would time out
eww() { command eww "$@" 9>&-; }
. ~/.config/eww/lib/eww-guard.sh; eww_guard "${1:-toggle}"

open_panel() {
  eww active-windows | grep -q "^window_dashboard:" && ~/.config/eww/dashboard/scripts/dashboard.sh close
  # panel and mixer never show together
  pgrep -x pavucontrol >/dev/null && ~/.config/eww/bar/scripts/mixer.sh close
  eww update panel_open=true screen="$(~/.config/hypr/scripts/screen-mode.sh status)"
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
  if eww active-windows | grep -qE "^(window_panel|panel_closer):"; then
    close_panel
  else
    open_panel
  fi
  ;;
esac
