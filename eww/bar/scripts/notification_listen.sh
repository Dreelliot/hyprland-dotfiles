#!/bin/bash
# notification_listen.sh - bell state for the bar, updated only when dunst reports a change.
# dunst sends PropertiesChanged on D-Bus whenever the number of shown or history
# notifications, or the paused (DND) state, changes.

STATUS=~/.config/eww/bar/scripts/notification_status.sh

"$STATUS"

dbus-monitor --session \
  "type='signal',path='/org/freedesktop/Notifications',interface='org.freedesktop.DBus.Properties',member='PropertiesChanged'" \
  2>/dev/null |
  while read -r line; do
    case "$line" in
    *member=PropertiesChanged*) "$STATUS" ;;
    esac
  done
