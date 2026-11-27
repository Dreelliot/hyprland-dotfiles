#!/bin/bash
# power.sh - actions for the eww power menu
# Shutdown, reboot and logout go through logout.sh (stops daemons, then hyprshutdown).
# Suspend needs no lock here: hypridle locks before sleeping.

case "$1" in
p-shutdown) ~/.config/hypr/scripts/logout.sh poweroff ;;
p-reboot) ~/.config/hypr/scripts/logout.sh reboot ;;
p-suspend) systemctl suspend ;;
p-logout) ~/.config/hypr/scripts/logout.sh ;;
esac
