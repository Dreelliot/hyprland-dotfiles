# eww_guard ACTION - call right after the script's eww() wrapper is defined.
# A busy or dead daemon must not make `eww open` / `eww update` start a second daemon (that split
# state left windows that could not be closed or switched). If the daemon does not answer within
# 3 s: say so and give up. Closing still resets the Esc submap, so keys never stay trapped.
eww_guard() {
  timeout 3 eww ping >/dev/null 2>&1 && return 0
  case "$1" in
  close | toggle) hyprctl dispatch 'hl.dsp.submap("reset")' >/dev/null 2>&1 ;;
  esac
  notify-send -t 4000 "eww is not responding" "Wait a moment and try again. If it stays like this, see README Gotchas."
  exit 1
}
