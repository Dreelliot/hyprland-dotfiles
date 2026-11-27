#!/bin/bash
# screenshot.sh [region|full] - saves to ~/Pictures/Screenshots and copies to the clipboard
DIR="$HOME/Pictures/Screenshots"
mkdir -p "$DIR"
FILE="$DIR/$(date +%Y-%m-%d_%H-%M-%S).png"

case "${1:-region}" in
full) grim "$FILE" ;;
*)
  GEOM=$(slurp) || exit 0 # Esc cancels
  grim -g "$GEOM" "$FILE"
  ;;
esac

wl-copy <"$FILE"
notify-send -i "$FILE" "Screenshot saved" "$FILE"
