#!/bin/sh

# Update the volume icon and label on volume_change events.

if [ "$SENDER" = "volume_change" ]; then
  VOLUME="$INFO"

  case "$VOLUME" in
    [6-9][0-9]|100) ICON="󰕾" ;;
    [3-5][0-9])     ICON="󰖀" ;;
    [1-9]|[1-2][0-9]) ICON="󰕿" ;;
    *)              ICON="󰖁" ;;
  esac

  # Mute in red, otherwise the default frost-blue default applies.
  if [ "$ICON" = "󰖁" ]; then
    COLOR=0xffbf616a
  else
    COLOR=0xff88c0d0
  fi

  sketchybar --set "$NAME" icon="$ICON" icon.color="$COLOR" label="$VOLUME%"
fi
