#!/bin/bash
# mixer.sh [3|4|close] - sound mixer (pavucontrol) that behaves like the panel:
#   opens floating below the bar, right edge under the cog (window rule in hyprland.lua)
#   closes on: Esc (submap "mixer" in hyprland.lua), clicking another window or the
#   empty desktop, or the same bar icon again.
# Tabs: 3 = output devices (speaker icon), 4 = input devices (mic icon)

CLASS="org.pulseaudio.pavucontrol"

# Focus follows the mouse in hyprland.lua (follow_mouse = 1), and moving the pointer from a
# floating window onto a tiled one also moves focus (float_switch_override_focus = 1).
# While the mixer is open, switch both off: only a real click elsewhere may move focus
# (which is what closes the mixer). Both are restored when it closes.
focus_on_click() {
  hyprctl repl 'hl.config({ input = { follow_mouse = 2, float_switch_override_focus = 0 } })' >/dev/null
}
focus_follows_mouse() {
  hyprctl repl 'hl.config({ input = { follow_mouse = 1, float_switch_override_focus = 1 } })' >/dev/null
}

close_mixer() {
  pkill -x pavucontrol
  hyprctl dispatch 'hl.dsp.submap("reset")' >/dev/null
  focus_follows_mouse
}

# Background watcher: once the mixer has focus, close it as soon as focus moves to
# another window or the desktop. Also leaves Esc mode if the mixer is closed another way.
watch_focus() {
  local sock="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"
  local seen=0 cls
  socat -u UNIX-CONNECT:"$sock" - | while read -r line; do
    case "$line" in
    activewindow\>\>*)
      cls=${line#activewindow>>}
      cls=${cls%%,*}
      if [ "$cls" = "$CLASS" ]; then
        seen=1
      elif [ "$seen" = 1 ]; then
        close_mixer
        break
      fi
      ;;
    closewindow\>\>*)
      if ! pgrep -x pavucontrol >/dev/null; then
        hyprctl dispatch 'hl.dsp.submap("reset")' >/dev/null
        focus_follows_mouse
        break
      fi
      ;;
    esac
  done
}

case "${1:-3}" in
close)
  close_mixer
  ;;
*)
  if pgrep -x pavucontrol >/dev/null; then
    close_mixer
  else
    # panel and mixer never show together: closing the panel moves focus,
    # so close it first and let focus settle before the mixer opens
    if eww active-windows | grep -q "^window_panel:"; then
      ~/.config/eww/panel/scripts/panel.sh close
      sleep 0.3
    fi
    eww active-windows | grep -q "^window_dashboard:" && ~/.config/eww/dashboard/scripts/dashboard.sh close
    focus_on_click
    pavucontrol -t "$1" >/dev/null 2>&1 &
    hyprctl dispatch 'hl.dsp.submap("mixer")' >/dev/null
    watch_focus &
    disown
  fi
  ;;
esac
