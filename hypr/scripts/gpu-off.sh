#!/bin/bash
# gpu-off.sh - run by Hyprland at login when undocked: switch the NVIDIA GPU fully off.
# Waits a few seconds so the autostart apps are up, then asks gpu-power (via sudo, no password:
# /etc/sudoers.d/gpu-power). If something still uses the GPU, it stays on and a notification
# says which program, so it can be fixed.

sleep 5
if ! out=$(sudo -n /usr/local/bin/gpu-power off 2>&1); then
  notify-send -a "Power" -u normal "NVIDIA GPU stays on" "$out"
fi
