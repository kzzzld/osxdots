#!/usr/bin/env bash

# Highlight the focused AeroSpace workspace using the Nord frost blue.

# Forced updates and reloads do not include the workspace-change payload.
focused_workspace="${FOCUSED_WORKSPACE:-}"
if [ -z "$focused_workspace" ]; then
  focused_workspace="$(aerospace list-workspaces --focused 2>/dev/null)" || exit 0
fi
[ -n "$focused_workspace" ] || exit 0

if [ "$1" = "$focused_workspace" ]; then
  sketchybar --set "$NAME" \
    background.drawing=on \
    background.color=0xff81a1c1 \
    label.color=0xff2e3440
else
  sketchybar --set "$NAME" \
    background.drawing=off \
    label.color=0xffd8dee9
fi
