#!/bin/bash
# sliders.sh - one reading of volume and brightness for the panel sliders.
# eww runs it every second, but only while the panel is open (:run-while panel_open).
# Brightness uses the same curve as the keys (-e2): perceived % = sqrt(current/max).

VOL=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{printf "%d", $2 * 100 + 0.5}')
BRIGHT=$(brightnessctl -m | awk -F, '{ printf "%d", ($3/$5)^(1/2)*100 + 0.5 }')

echo "{\"volume\": $VOL, \"brightness\": $BRIGHT}"
