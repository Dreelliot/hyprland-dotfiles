#!/bin/bash
# (set also writes ~/.cache/lock-wall.jpg for hyprlock)
# walls.sh refresh | folder NAME | set PATH
# Themes page: wallpapers from ~/walls/bkg/<folder>/, thumbnails cached in ~/.cache/wallthumbs/.
# Fills the eww variable `walls`: {"folders": [...], "count": N, "rows": [[{path, thumb, res, name, cur}, ...], ...]}

WALLS=~/walls/bkg
CACHE=~/.cache/wallthumbs
COLS=4
mkdir -p "$CACHE"

# one tab-separated line per wallpaper: path, thumbnail, resolution, name.
# A thumbnail is made only when missing or older than its wallpaper.
scan() {
  local dir=$WALLS
  [ "$1" != all ] && dir=$WALLS/$1
  find "$dir" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | sort |
    while read -r f; do
      key=$(printf '%s' "$f" | md5sum | cut -c1-16)
      thumb=$CACHE/$key.jpg
      if [ ! -s "$thumb" ] || [ "$f" -nt "$thumb" ]; then
        # 2x the shown size (188x106), cropped to fill
        vipsthumbnail "$f" --size 376x212 --smartcrop centre -o "$thumb[Q=85]" 2>/dev/null
        echo "$(vipsheader -f width "$f" 2>/dev/null)x$(vipsheader -f height "$f" 2>/dev/null)" >"$CACHE/$key.res"
      fi
      printf '%s\t%s\t%s\t%s\n' "$f" "$thumb" "$(cat "$CACHE/$key.res")" "$(basename "${f%.*}")"
    done
}

refresh() {
  local folder current folders
  folder=$(eww get walls_folder)
  current=$(awww query 2>/dev/null | sed -n 's/.*image: //p' | head -1)
  folders=$(find "$WALLS" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort |
    jq -Rsc 'split("\n") | map(select(length > 0))')
  eww update walls="$(scan "$folder" | jq -Rsc --argjson cols $COLS --arg cur "$current" --argjson folders "$folders" '
    split("\n") | map(select(length > 0) | split("\t")
      | {path: .[0], thumb: .[1], res: .[2], name: .[3], cur: (.[0] == $cur)})
    | {folders: $folders, count: length, rows: [range(0; length; $cols) as $i | .[$i:$i + $cols]]}')"
}

case "$1" in
refresh) refresh ;;
folder)
  eww update walls_folder="$2"
  refresh
  ;;
set)
  awww img "$2" --transition-type grow --transition-duration 1 --transition-fps 60
  # hyprlock needs a fixed path: keep a JPEG copy of the current wallpaper there
  vips copy "$2" "$HOME/.cache/lock-wall.jpg[Q=90]" 2>/dev/null
  refresh
  ;;
esac
