#!/usr/bin/env bash
# start-waybar.sh - keep waybar running with its workspace buttons.
#
# Waybar switches off hyprland/workspaces for the rest of its life when
# Hyprland's IPC answers with nothing while the bar is being built. That
# happens at login and every time DP-1 drops out and comes back (waking the
# monitor, Sunshine streams): the bar is rebuilt mid-change. A restart a
# moment later always brings the buttons back, so watch the log and restart.
# Also restarts waybar if it exits.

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
