#!/usr/bin/env bash
set -eo pipefail

area=$(slurp) || exit 0
if ! text=$(grim -g "$area" - | tesseract stdin stdout -l eng+ces+vie); then
    notify-send "Text recognition failed"
    exit 1
fi

if [[ -n $text ]]; then
    printf '%s' "$text" | wl-copy
    notify-send "Text copied to clipboard"
else
    notify-send "No text found"
fi
