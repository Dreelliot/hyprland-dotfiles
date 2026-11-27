#!/bin/bash
# notifications.sh - open or close the notification center (rofi), right under the bar's bell/cog.
# Closes on Esc, a click outside, or the bell again. Never shown together with the panel or mixer.

MODE="notifications:$HOME/.config/eww/bar/scripts/notif_rofi.sh"

# the bell again closes it
if pgrep -f -- "-modi $MODE" >/dev/null; then
  pkill -f -- "-modi $MODE"
  exit 0
fi

# panel and mixer never show together with it
eww active-windows | grep -q "^window_panel:" && ~/.config/eww/panel/scripts/panel.sh close
pgrep -x pavucontrol >/dev/null && ~/.config/eww/bar/scripts/mixer.sh close

eww active-windows | grep -q "^window_dashboard:" && ~/.config/eww/dashboard/scripts/dashboard.sh close

# popups still on screen go into the history, so the list shows everything
dunstctl close-all

# right edge under the cog: the bar leaves 10% of the screen width on each side.
# rofi's layer starts below the bar, so 6px down is just under it.
# On Wayland rofi counts x-offset inward from the anchored edge: positive = to the left.
WIDTH=$(hyprctl monitors -j | jq -r '.[] | select(.focused) | (.width / .scale) | floor')
RIGHT=$(((${WIDTH:-1280} * 10 + 50) / 100))

# -no-hover-select: config.rasi has hover-select on (good for the launcher), but here it
# pulls the selection back under the pointer, so the wheel could not scroll the list.
# -scroll-method 1: scroll row by row instead of a page at a time.
rofi -show notifications -modi "$MODE" \
  -theme ~/.config/rofi/notifications.rasi \
  -theme-str "window { x-offset: ${RIGHT}px; y-offset: 6px; }" \
  -show-icons -no-custom \
  -no-hover-select -scroll-method 1 \
  -me-select-entry '' -me-accept-entry MousePrimary &
