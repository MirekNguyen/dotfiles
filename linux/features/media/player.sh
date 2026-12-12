#!/usr/bin/env bash
set -eu

player=$(playerctl -a status -f '{{playerInstance}} {{status}}' 2>/dev/null |
    awk 'NR == 1 {p=$1} $2 == "Playing" {p=$1; exit} END {print p}')
[[ -n $player ]] || exit 0

if [[ $1 == focus ]]; then
    service=org.mpris.MediaPlayer2.$player
    pid=$(busctl --user call org.freedesktop.DBus /org/freedesktop/DBus \
        org.freedesktop.DBus GetConnectionUnixProcessID s "$service")
    hyprctl dispatch "hl.dsp.focus({window='pid:${pid#u }'})"
else
    exec playerctl -p "$player" "$@"
fi
