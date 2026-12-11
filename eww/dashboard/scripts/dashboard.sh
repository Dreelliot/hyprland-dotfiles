#!/bin/bash
# dashboard.sh open|close|toggle|next|prev|up|down|page N
# The dashboard opens from the bar's Arch icon, always on page 1 (Controls).
# Pages: 0 = Themes, 1 = Controls, 2 = Telemetry. "up"/"down" come from scrolling over the dots.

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

PAGES=3
D=~/.config/eww

open_dash() {
  # never shown together with the panel, mixer or notification center
  eww active-windows | grep -q "^window_panel:" && $D/panel/scripts/panel.sh close
  pgrep -x pavucontrol >/dev/null && $D/bar/scripts/mixer.sh close
  pkill -f -- "-modi notifications:"

  eww update dash_page=0 dash_open=true dash_tele=false
  eww update power_profile="$(powerprofilesctl get)" screen="$(~/.config/hypr/scripts/screen-mode.sh status)"
  eww open dashboard_closer
  eww open window_dashboard
  # eww's stack shows its first page when the window opens, whatever dash_page says;
  # switching the page once it is open makes it follow
  eww update dash_page=1
  hyprctl dispatch 'hl.dsp.submap("dashboard")' >/dev/null
}

close_dash() {
  for w in window_dashboard dashboard_closer; do
    eww active-windows | grep -q "^$w:" && eww close "$w"
  done
  eww update dash_open=false dash_tele=false
  hyprctl dispatch 'hl.dsp.submap("reset")' >/dev/null
}

# every page change goes through here: Telemetry's polls run only while page 2 shows
set_page() {
  eww update dash_page="$1" dash_tele=$([ "$1" = 2 ] && echo true || echo false)
  # Themes: build the wallpaper list in the background. 9>&- closes the lock fd, so making
  # thumbnails doesn't block the other dashboard/panel commands meanwhile.
  if [ "$1" = 0 ]; then
    $D/dashboard/scripts/walls.sh refresh 9>&- &
  fi
}

next_page() {
  P=$(eww get dash_page)
  [ "$P" -lt $((PAGES - 1)) ] && set_page $((P + 1))
}

prev_page() {
  P=$(eww get dash_page)
  [ "$P" -gt 0 ] && set_page $((P - 1))
}

case "$1" in
open) open_dash ;;
close) close_dash ;;
toggle)
  if eww active-windows | grep -qE "^(window_dashboard|dashboard_closer):"; then
    close_dash
  else
    open_dash
  fi
  ;;
next | down) next_page ;;
prev | up) prev_page ;;
page) set_page "$2" ;;
esac
