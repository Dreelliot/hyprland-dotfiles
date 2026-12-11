#!/bin/bash
# capture.sh [open|close|toggle] - capture bar (Super+Shift+S)
# While a recording runs, toggle stops it instead of opening the bar.

# stop a running recording first: it needs no eww, so it works even when eww is busy
if [ "${1:-toggle}" = toggle ] && pgrep -x wf-recorder >/dev/null; then
  pkill -INT -x wf-recorder
  exit 0
fi

if [ -z "$EWW_UI_LOCKED" ]; then
  exec 9>"$XDG_RUNTIME_DIR/eww-ui.lock"
  flock -w 3 9 || exit 1
  export EWW_UI_LOCKED=1
fi
eww() { command eww "$@" 9>&-; }
. ~/.config/eww/lib/eww-guard.sh; eww_guard "${1:-toggle}"

open_bar() {
  eww active-windows | grep -q "^window_dashboard:" && ~/.config/eww/dashboard/scripts/dashboard.sh close
  eww active-windows | grep -q "^window_panel:" && ~/.config/eww/panel/scripts/panel.sh close
  eww open capture_closer
  eww open window_capture
  hyprctl dispatch 'hl.dsp.submap("capture")' >/dev/null
}

close_bar() {
  for w in window_capture capture_closer; do
    eww update cap_open=
    eww active-windows | grep -q "^$w:" && eww close "$w"
  done
  hyprctl dispatch 'hl.dsp.submap("reset")' >/dev/null
}

start_capture() {
  local mode area audio fps dir file geom
  local -a args
  mode=$(eww get cap_mode); area=$(eww get cap_area)
  audio=$(eww get cap_audio); fps=$(eww get cap_fps)

  close_bar
  exec 9>&- # release the UI lock: slurp and wf-recorder can run long, and must not hold it

  if [ "$mode" = Screenshot ]; then
    sleep 0.3 # let the bar disappear first
    if [ "$area" = Region ]; then
      exec ~/.config/hypr/scripts/screenshot.sh region
    else
      exec ~/.config/hypr/scripts/screenshot.sh full
    fi
  fi

  # the bar's mic icon is a mute toggle: a muted mic would record silence
  if [ "$audio" = Microphone ] && [ "$(pactl get-source-mute @DEFAULT_SOURCE@)" = "Mute: yes" ]; then
    notify-send "Microphone is muted" "Unmute it with the mic icon in the bar, then try again"
    exit 1
  fi

  dir=$HOME/Videos/Recordings
  mkdir -p "$dir"
  file=$dir/$(date +%Y-%m-%d_%H-%M-%S).mp4
  args=(-c h264_vaapi -d /dev/dri/renderD128
    -F 'scale_vaapi=format=nv12:out_color_matrix=bt709:out_range=full'
    -p color_range=pc -p colorspace=bt709 -p color_primaries=bt709 -p color_trc=bt709
    -r "${fps%% *}")
  case "$audio" in
  "System audio") args+=(--audio="$(pactl get-default-sink).monitor") ;;
  Microphone) args+=(--audio="$(pactl get-default-source)") ;;
  esac
  if [ "$area" = Region ]; then
    geom=$(slurp) || exit 0 # Esc cancels
    args+=(-g "$geom")
  fi

  # detached; the notification fires when wf-recorder ends (Super+Shift+S again stops it)
  (
    wf-recorder "${args[@]}" -f "$file"
    notify-send -i video-x-generic "Recording saved" "$file"
  ) >/dev/null 2>&1 &
  disown
  notify-send -t 2000 "Recording started" "Super+Shift+S again to stop"
}

case "${1:-toggle}" in
open) open_bar ;;
close) close_bar ;;
drop)
  [ "$(eww get cap_open)" = "$2" ] && eww update cap_open= || eww update cap_open="$2"
  ;;
pick)
  eww update "$2=$3" cap_open=
  ;;
start) start_capture ;;
*)
  if pgrep -x wf-recorder >/dev/null; then
    pkill -INT -x wf-recorder
  elif eww active-windows | grep -qE "^(window_capture|capture_closer):"; then
    close_bar
  else
    open_bar
  fi
  ;;
esac
