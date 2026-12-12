#!/bin/sh
# hyprland/sunshine.lua reads these flags.

flag="$XDG_RUNTIME_DIR/sunshine-streaming"
switching="$XDG_RUNTIME_DIR/sunshine-switching"

touch "$switching"
hyprctl reload
sleep 1
case "$1" in
stream) touch "$flag" ;;
desktop) rm -f "$flag" ;;
esac
rm -f "$switching"
hyprctl reload
if [ "$1" = desktop ]; then
    "$(dirname "$(readlink -f "$0")")/mute.sh" off
fi
