#!/usr/bin/env bash

# Keep the SketchyBar workspace items in sync with AeroSpace.
#
# With persistent-workspaces disabled, AeroSpace only reports a workspace once
# it exists, so the list grows/shrinks at runtime. Building the items once in
# sketchybarrc therefore misses every workspace created afterwards. This script
# instead (re)creates an item for every existing workspace, removes the ones
# that disappeared, and highlights the focused workspace.

FONT_LABEL="JetBrainsMono Nerd Font:Bold:14.0"

ACTIVE_BG=0xff81a1c1   # Nord frost blue
ACTIVE_FG=0xff2e3440   # Nord polar night
IDLE_FG=0xffd8dee9     # Nord snow storm

STATE="${TMPDIR:-/tmp}/sketchybar_aerospace_spaces"

focused="${FOCUSED_WORKSPACE:-}"
[ -n "$focused" ] || focused="$(aerospace list-workspaces --focused 2>/dev/null)"
[ -n "$focused" ] || exit 0

existing="$(aerospace list-workspaces --all 2>/dev/null | sort -n)"
[ -n "$existing" ] || exit 0

# Create an item for every workspace that currently exists.
while IFS= read -r sid; do
  [ -n "$sid" ] || continue
  if ! sketchybar --query "space.$sid" >/dev/null 2>&1; then
    sketchybar --add item "space.$sid" left \
      --set "space.$sid" \
        icon.drawing=off \
        label="$sid" \
        label.font="$FONT_LABEL" \
        label.width=24 \
        label.align=center \
        label.color="$IDLE_FG" \
        label.padding_left=0 \
        label.padding_right=0 \
        background.drawing=off \
        background.color="$ACTIVE_BG" \
        background.corner_radius=6 \
        background.height=26 \
        click_script="aerospace workspace $sid" \
        script="$CONFIG_DIR/plugins/aerospace.sh $sid" \
      --subscribe "space.$sid" aerospace_workspace_change
  fi
  # Keep the workspaces ordered left of the spacer/front-app.
  sketchybar --move "space.$sid" before space.pad
done <<< "$existing"

# Remove items for workspaces that no longer exist (empty, unfocused, and not
# persistent).
if [ -f "$STATE" ]; then
  while IFS= read -r sid; do
    [ -n "$sid" ] || continue
    printf '%s\n' "$existing" | grep -qxF "$sid" || sketchybar --remove "space.$sid" 2>/dev/null
  done < "$STATE"
fi
printf '%s\n' "$existing" > "$STATE"

# Highlight the focused workspace and dim the rest.
while IFS= read -r sid; do
  [ -n "$sid" ] || continue
  if [ "$sid" = "$focused" ]; then
    sketchybar --set "space.$sid" background.drawing=on background.color="$ACTIVE_BG" label.color="$ACTIVE_FG"
  else
    sketchybar --set "space.$sid" background.drawing=off label.color="$IDLE_FG"
  fi
done <<< "$existing"
