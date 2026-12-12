#!/usr/bin/env bash
# An empty Hyprland reply disables workspace buttons until Waybar restarts.

log="$XDG_RUNTIME_DIR/waybar.log"
while true; do
    : >"$log"
    waybar >>"$log" 2>&1 &
    pid=$!
    grep -q -m1 'Disabling module "hyprland/workspaces"' < <(tail -n +1 -F --pid="$pid" "$log" 2>/dev/null)
    kill "$pid" 2>/dev/null
    wait "$pid" 2>/dev/null
    sleep 2
done
