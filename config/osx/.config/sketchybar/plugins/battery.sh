#!/bin/sh

# Show battery level with a colour that reflects urgency (Nord aurora).

PERCENTAGE="$(pmset -g batt | grep -Eo "[0-9]+%" | cut -d% -f1)"
CHARGING="$(pmset -g batt | grep 'AC Power')"

if [ "$PERCENTAGE" = "" ]; then
  exit 0
fi

case "${PERCENTAGE}" in
  9[0-9]|100) ICON=""; COLOR=0xffa3be8c ;;  # nord14 green
  [6-8][0-9]) ICON=""; COLOR=0xffa3be8c ;;
  [3-5][0-9]) ICON=""; COLOR=0xffebcb8b ;;  # nord13 yellow
  [1-2][0-9]) ICON=""; COLOR=0xffd08770 ;;  # nord12 orange
  *)          ICON=""; COLOR=0xffbf616a ;;  # nord11 red
esac

if [ "$CHARGING" != "" ]; then
  ICON=""
  COLOR=0xffa3be8c
fi

sketchybar --set "$NAME" icon="$ICON" icon.color="$COLOR" label="${PERCENTAGE}%"
