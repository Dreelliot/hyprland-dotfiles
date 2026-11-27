#!/bin/bash

if [ -z "$HYPRLAND_INSTANCE_SIGNATURE" ]; then
  HYPRLAND_INSTANCE_SIGNATURE=$(ls -t /run/user/$(id -u)/hypr/ | head -1)
fi

generate() {
  ACTIVE=$(hyprctl monitors -j | jq '.[] | select(.focused == true) | .activeWorkspace.id' 2>/dev/null)
  ACTIVE=${ACTIVE:-0}

  # .id > 0 skips special workspaces (they have negative ids)
  OCCUPIED=$(hyprctl workspaces -j | jq -r '.[] | select(.windows > 0 and .id > 0) | .id' 2>/dev/null | tr '\n' ' ')

  # Always show 1-3; grow up to the highest active or occupied workspace (max 10)
  MAX=3
  for id in $ACTIVE $OCCUPIED; do
    [ "$id" -gt "$MAX" ] && MAX=$id
  done
  [ "$MAX" -gt 10 ] && MAX=10

  echo -n '['
  for ((i = 1; i <= MAX; i++)); do
    [ "$i" -gt 1 ] && echo -n ','
    if [ "$i" -eq "$ACTIVE" ]; then
      STATE="active"
    elif [[ " $OCCUPIED " =~ " $i " ]]; then
      STATE="occupied"
    else
      STATE="empty"
    fi
    echo -n "{\"id\": $i, \"state\": \"$STATE\"}"
  done
  echo ']'
}

generate

SOCKET_PATH="/run/user/$(id -u)/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"

if [ -S "$SOCKET_PATH" ]; then
  socat -u UNIX-CONNECT:"$SOCKET_PATH" - | while read -r line; do
    case ${line%>>*} in
    workspace | focusedmon | destroyworkspace | createworkspace | urgent | openwindow | closewindow | movewindow | movewindowv2)
      generate
      ;;
    esac
  done
else
  echo "Error: Hyprland socket not found" >&2
fi
