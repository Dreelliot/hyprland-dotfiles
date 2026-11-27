#!/bin/bash
# popup_open.sh WINDOW - open a list popup (wifi_popup, bluetooth_popup) directly left of the panel.
# The panel's right edge sits under the bar's cog, 10% of the screen width from the right,
# and the panel is 260px wide. The popup goes 10px to its left, top edges aligned.

WINDOW="$1"
PANEL_WIDTH=260
GAP=10
TOP=6

# logical width of the focused screen (pixels / scale)
WIDTH=$(hyprctl monitors -j | jq -r '.[] | select(.focused) | (.width / .scale) | floor')
WIDTH=${WIDTH:-1280}

X=$(((WIDTH * 10 + 50) / 100 + PANEL_WIDTH + GAP))

eww open "$WINDOW" --anchor "top right" --pos "${X}x${TOP}"
