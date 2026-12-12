#!/bin/sh

muted="$XDG_RUNTIME_DIR/sunshine-muted"

case "$1" in
on)
    pactl list sinks short | awk '$2 !~ /^sink-sunshine/ {print $2}' | while read -r sink; do
        [ "$(pactl get-sink-mute "$sink")" = "Mute: no" ] || continue
        pactl set-sink-mute "$sink" 1 && echo "$sink" >>"$muted"
    done
    ;;
off)
    [ -f "$muted" ] || exit 0
    while read -r sink; do
        pactl set-sink-mute "$sink" 0
    done <"$muted"
    rm -f "$muted"
    ;;
esac
