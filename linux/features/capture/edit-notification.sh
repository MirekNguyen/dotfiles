#!/bin/sh

action=$(notify-send -a Hyprshot -i "$1" -t 8000 -A edit=Edit \
    "Screenshot saved" "Copied to clipboard")
if [ "$action" = edit ]; then
    exec waytator "$1"
fi
