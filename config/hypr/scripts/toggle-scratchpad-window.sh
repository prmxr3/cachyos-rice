#!/usr/bin/env bash
# Toggle the focused window in/out of the special (scratchpad) workspace.
# In a normal workspace -> send it to the scratchpad.
# In the scratchpad     -> bring it back to the workspace shown on the focused monitor.

ws=$(hyprctl activewindow -j | jq -r '.workspace.name // empty')
[ -z "$ws" ] && exit 0   # no focused window

if [[ $ws == special* ]]; then
    target=$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .activeWorkspace.id')
    hyprctl dispatch "hl.dsp.window.move({ workspace = $target })"
else
    hyprctl dispatch 'hl.dsp.window.move({ workspace = "special" })'
fi
