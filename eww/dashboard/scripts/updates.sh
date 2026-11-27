#!/bin/bash
# updates.sh - pending updates for the dashboard: {"repo": N, "aur": N}
# checkupdates (pacman-contrib) uses a temporary copy of the database, so it never locks pacman.
repo=$(checkupdates 2>/dev/null | wc -l)
aur=$(yay -Qua 2>/dev/null | wc -l)
printf '{"repo": %d, "aur": %d}\n' "$repo" "$aur"
