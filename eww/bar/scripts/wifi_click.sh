#!/bin/bash
# wifi_click.sh - bar Wi-Fi icon: open the panel together with the Wi-Fi list next to it.
# If the Wi-Fi list is already open, close the panel (and with it the list).

if eww active-windows | grep -q "^wifi_popup:"; then
  ~/.config/eww/panel/scripts/panel.sh close
  exit 0
fi

eww active-windows | grep -q "^window_panel:" || ~/.config/eww/panel/scripts/panel.sh open
~/.config/eww/corner/scripts/toggle_popup.sh wifi
