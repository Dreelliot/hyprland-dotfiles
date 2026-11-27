#!/bin/bash
# player.sh - the current media player for the dashboard's Controls page and the panel's player.
# Works with any MPRIS player (Firefox, Spotify, mpv, ...).
#   player.sh          -> one JSON line per change (eww deflisten); status "none" when nothing plays
#   player.sh pos      -> playback position and length, for the seek slider (eww defpoll)
#   player.sh seek PCT -> jump to PCT % of the track (the seek slider's onchange)
#   player.sh art URL  -> local path of the cover (downloads and caches web covers)

ART=~/.cache/eww/art
LEN_CACHE=${XDG_RUNTIME_DIR:-/tmp}/eww-player-length
NONE='{"status": "none", "next": false, "prev": false}'
SEP=$'\x1f' # field separator; unlike a tab, two in a row keep an empty field (no artist)

art() {
  case "$1" in
  file://*) printf '%s' "${1#file://}" ;;
  http*)
    mkdir -p "$ART"
    local f="$ART/$(printf '%s' "$1" | md5sum | cut -c1-16)"
    [ -s "$f" ] || curl -sfL --max-time 5 -o "$f" "$1" || rm -f "$f"
    [ -s "$f" ] && printf '%s' "$f"
    ;;
  esac
}

# can PLAYER CanGoNext|CanGoPrevious -> true/false (Firefox has no next on a single video)
can() {
  busctl --user get-property "org.mpris.MediaPlayer2.$1" /org/mpris/MediaPlayer2 \
    org.mpris.MediaPlayer2.Player "$2" 2>/dev/null | grep -q true && echo true || echo false
}

# microseconds -> m:ss (h:mm:ss past an hour)
mmss() {
  awk -v us="$1" 'BEGIN {
    s = int(us / 1000000); h = int(s / 3600); m = int(s % 3600 / 60); s = s % 60
    if (h > 0) printf "%d:%02d:%02d", h, m, s; else printf "%d:%02d", m, s }'
}

# Firefox forgets the position and length for a while after a seek (it reports 0 and "0.0"
# until the page sends them again, e.g. on pause). The last real reading is kept in
# LEN_CACHE (length, title, position, time read) and used then: counting on while
# playing, standing still while paused.
now_us() { date +%s%6N; }

# written to a temporary file and moved into place, so a reader never sees half a file
save() {
  printf '%s\n' "$1$SEP$2$SEP$3$SEP$(now_us)" >"$LEN_CACHE.$$" && mv -f "$LEN_CACHE.$$" "$LEN_CACHE"
}

pos() {
  local cur len title status clen ctitle cpos ctime
  IFS=$SEP read -r cur len title status < <(playerctl metadata --format \
    "{{position}}$SEP{{default(mpris:length, 0)}}$SEP{{xesam:title}}$SEP{{status}}" 2>/dev/null)
  if [ -z "$cur" ]; then
    echo '{"pos": 0, "len": 0, "ptime": "", "ltime": ""}'
    return
  fi
  cur=${cur%%.*}
  len=${len%%.*}

  if [ "${len:-0}" -gt 0 ]; then
    save "$len" "$title" "$cur" # a real reading
  elif [ -r "$LEN_CACHE" ]; then
    IFS=$SEP read -r clen ctitle cpos ctime <"$LEN_CACHE"
    if [ "$ctitle" = "$title" ]; then
      len=$clen
      cur=$cpos
      [ "$status" = Playing ] && cur=$((cpos + $(now_us) - ctime))
      [ "$cur" -gt "$len" ] && cur=$len
      save "$len" "$title" "$cur"
    fi
  fi

  printf '{"pos": %d, "len": %d, "ptime": "%s", "ltime": "%s"}\n' \
    "$cur" "${len:-0}" "$(mmss "$cur")" "$(mmss "${len:-0}")"
}

# Dragging the slider calls this many times a second: each call waits a moment and only the
# last one seeks. Only a real jump (over 2 s) seeks, so the slider following playback never
# stutters it.
SEEK_TOKEN=${XDG_RUNTIME_DIR:-/tmp}/eww-player-seek
seek() {
  local cur len title target
  echo $$ >"$SEEK_TOKEN"
  sleep 0.25
  [ "$(cat "$SEEK_TOKEN" 2>/dev/null)" = $$ ] || return
  read -r cur len < <(pos | jq -r '"\(.pos) \(.len)"')
  target=$(awk -v len="${len:-0}" -v cur="${cur:-0}" -v pct="$1" 'BEGIN {
    t = len * pct / 100
    d = t - cur; if (d < 0) d = -d
    if (len > 0 && d > 2000000) { printf "%d", t; exit 0 }
    exit 1 }') || return
  title=$(playerctl metadata xesam:title 2>/dev/null)
  playerctl position "$(awk -v t="$target" 'BEGIN { printf "%.3f", t / 1000000 }')"
  save "$len" "$title" "$target" # where we jumped to, for when Firefox forgets
}

# the whole player state as one JSON line
state() {
  local line status title artist url name inst
  line=$(playerctl metadata --format \
    "{{status}}$SEP{{title}}$SEP{{artist}}$SEP{{mpris:artUrl}}$SEP{{playerName}}$SEP{{playerInstance}}" \
    2>/dev/null)
  if [ -z "$line" ]; then
    echo "$NONE"
    return
  fi
  IFS=$SEP read -r status title artist url name inst <<<"$line"
  jq -cn --arg s "$status" --arg t "$title" --arg a "$artist" --arg n "$name" \
    --arg art "$(art "$url")" \
    --argjson next "$(can "$inst" CanGoNext)" \
    --argjson prev "$(can "$inst" CanGoPrevious)" \
    '{status: $s, title: $t, artist: $a, player: $n, art: $art, next: $next, prev: $prev}'
}

case "$1" in
art)
  art "$2"
  exit 0
  ;;
pos)
  pos
  exit 0
  ;;
seek)
  seek "$2"
  exit 0
  ;;
esac

# Print the state now, then again whenever a player changes anything (track, play/pause,
# next/previous becoming available) or a player starts or quits. A burst of signals is
# merged into one check, and a line is printed only when something actually changed.
last=""
emit() {
  local s
  s=$(state)
  [ "$s" != "$last" ] && echo "$s"
  last=$s
}

emit
dbus-monitor --session \
  "type='signal',interface='org.freedesktop.DBus.Properties',member='PropertiesChanged',path='/org/mpris/MediaPlayer2'" \
  "type='signal',interface='org.freedesktop.DBus',member='NameOwnerChanged',arg0namespace='org.mpris.MediaPlayer2'" \
  2>/dev/null |
  while read -r line; do
    [[ "$line" == signal* ]] || continue
    while read -r -t 0.2 _; do :; done # merge the rest of the burst
    emit
  done
