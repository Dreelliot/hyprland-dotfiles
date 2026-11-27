#!/bin/bash
# clipboard.sh - pick an item from the cliphist history with rofi, copy it,
# then paste it into the window that was focused before rofi opened.

# Remember which app to paste into (terminals paste with Ctrl+Shift+V)
CLASS=$(hyprctl activewindow -j | jq -r '.class // empty')

PICK=$(cliphist list | rofi -dmenu -theme ~/.config/rofi/clipboard.rasi) || exit 0 # Esc cancels
[ -z "$PICK" ] && exit 0

echo "$PICK" | cliphist decode | wl-copy

# Without wtype, stop here: the item is on the clipboard, paste by hand
command -v wtype >/dev/null || exit 0

sleep 0.15 # give focus time to return to the window after rofi closes

case "$CLASS" in
kitty | foot | Alacritty | org.wezfurlong.wezterm | com.mitchellh.ghostty)
  wtype -M ctrl -M shift v -m shift -m ctrl
  ;;
*)
  wtype -M ctrl v -m ctrl
  ;;
esac
