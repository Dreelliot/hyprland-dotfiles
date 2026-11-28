#!/bin/bash
# apps.sh - the app launcher (Super+R): rofi's app list; the picked app opens on a free workspace.
# rofi starts apps itself (its app list ignores -run-command), so this watches Hyprland's events
# instead: the first new window after you pick an app moves to the first empty workspace, and
# the view follows it. Also works when the app is already running (Firefox opening another
# window). Esc in rofi: nothing happens. Launched on an empty workspace: the app stays there.

SOCK="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"

# start listening before rofi closes, so a fast app's window can't be missed
coproc EVENTS { exec socat -u UNIX-CONNECT:"$SOCK" -; }
trap 'kill "$EVENTS_PID" 2>/dev/null' EXIT

rofi -show drun || exit 0 # Esc: nothing picked

# forget events from while the menu was open
while read -r -t 0.05 _ <&"${EVENTS[0]}"; do :; done

# the app's window: wait up to 10 s (Firefox can be slow to start)
end=$((SECONDS + 10))
while [ "$SECONDS" -lt "$end" ] && read -r -t $((end - SECONDS)) line <&"${EVENTS[0]}"; do
  case "$line" in
  openwindow\>\>*)
    addr=${line#openwindow>>}
    addr=0x${addr%%,*}
    ws=$(hyprctl clients -j | jq -r --arg a "$addr" '.[] | select(.address == $a) | .workspace.id')
    others=$(hyprctl clients -j | jq --arg a "$addr" --argjson w "${ws:-0}" \
      '[.[] | select(.workspace.id == $w and .address != $a)] | length')
    if [ "${others:-0}" -gt 0 ]; then
      hyprctl dispatch "hl.dsp.window.move({ workspace = \"empty\", window = \"address:$addr\" })" >/dev/null
      hyprctl dispatch "hl.dsp.focus({ window = \"address:$addr\" })" >/dev/null
    fi
    break
    ;;
  esac
done
