#!/bin/bash
# screen-mode.sh status | night on|off|toggle | warmth K | reading on|off|toggle | restore
# Night light: hyprsunset color temperature (warmth in kelvin, lower = warmer).
# Reading mode: a screen shader (hypr/shaders/reading.frag) that turns white pages dark and keeps colors.
# State lives in ~/.local/state/screen-mode, so it survives logouts:
#   hyprland.lua reads `reading` on every (re)load; the autostart and hypridle's on-resume run `restore`.
# Prints the state as JSON; after a change it also updates eww's `screen` variable.

STATE=${XDG_STATE_HOME:-$HOME/.local/state}/screen-mode
SHADER=$HOME/.config/hypr/shaders/reading.frag

night=0 warmth=4500 reading=0
[ -f "$STATE" ] && . "$STATE"

save() {
  mkdir -p "${STATE%/*}"
  printf 'night=%s\nwarmth=%s\nreading=%s\n' "$night" "$warmth" "$reading" >"$STATE"
}

apply_sunset() {
  if [ "$night" = 1 ]; then
    hyprctl hyprsunset temperature "$warmth" >/dev/null
  else
    hyprctl hyprsunset identity >/dev/null
  fi
}

apply_shader() {
  local path=""
  [ "$reading" = 1 ] && path=$SHADER
  hyprctl repl "hl.config({ decoration = { screen_shader = \"$path\" } })" >/dev/null
}

# flip on|off|toggle CURRENT -> 1 or 0
flip() {
  case "$1" in
  on) echo 1 ;;
  off) echo 0 ;;
  *) [ "$2" = 1 ] && echo 0 || echo 1 ;;
  esac
}

bool() { [ "$1" = 1 ] && echo true || echo false; }

case "$1" in
night)
  night=$(flip "$2" "$night")
  save
  apply_sunset
  ;;
warmth)
  # from the slider (may be "4512.5"); moving it turns the night light on
  w=${2%.*}
  [[ $w =~ ^[0-9]+$ ]] && [ "$w" -ge 1000 ] && [ "$w" -le 6500 ] && warmth=$w
  night=1
  save
  apply_sunset
  ;;
reading)
  reading=$(flip "$2" "$reading")
  save
  apply_shader
  ;;
restore)
  # hypridle dims with `gamma 50`; this puts back gamma and the night light
  hyprctl hyprsunset gamma 100 >/dev/null
  apply_sunset
  ;;
esac

out="{\"night\": $(bool "$night"), \"warmth\": $warmth, \"reading\": $(bool "$reading")}"
case "$1" in
night | warmth | reading) pgrep -x eww >/dev/null && eww update screen="$out" ;;
esac
echo "$out"
