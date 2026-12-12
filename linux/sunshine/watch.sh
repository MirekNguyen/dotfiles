#!/usr/bin/env bash
# Sunshine skips prep hooks on disconnect and reconnect.

GRACE=120
here="$(dirname "$(readlink -f "$0")")"
flag="$XDG_RUNTIME_DIR/sunshine-streaming"
timer=

tail -n 0 -F "$HOME/.config/sunshine/sunshine.log" 2>/dev/null | while read -r line; do
  case "$line" in
  *"CLIENT CONNECTED"*)
    [ -n "$timer" ] && kill "$timer" 2>/dev/null
    timer=
    [ -e "$flag" ] || "$here/display.sh" stream
    ;;
  *"CLIENT DISCONNECTED"*)
    [ -n "$timer" ] && kill "$timer" 2>/dev/null
    "$here/mute.sh" on
    (sleep "$GRACE" && [ -e "$flag" ] && "$here/display.sh" desktop) &
    timer=$!
    ;;
  esac
done
