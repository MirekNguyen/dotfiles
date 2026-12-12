#!/usr/bin/env bash
set -uo pipefail

GRACE=5

active=$(hyprctl activewindow -j) || exit 1
pid=$(jq -er '.pid | select(. > 0)' <<<"$active") || exit 0
class=$(jq -r '.class // ""' <<<"$active")

# Helium and its installed web apps can share a process.
case "$class" in
  helium|chrome-*|crx_*) filter=$class ;;
  *) filter="" ;;
esac

win_addrs() {
  hyprctl clients -j | jq -r --argjson pid "$pid" --arg class "$filter" \
    '.[] | select(.pid == $pid and ($class == "" or .class == $class)) | .address'
}

while read -r addr; do
  [ -n "$addr" ] || continue
  hyprctl dispatch "hl.dsp.window.close({ window = \"address:$addr\" })" >/dev/null 2>&1
done < <(win_addrs)

[[ -z $filter ]] || exit 0

# Only terminate tray apps once all save prompts have closed.
(
  sleep "$GRACE"
  kill -0 "$pid" 2>/dev/null || exit 0
  remaining=$(win_addrs) || exit 0
  [ -z "$remaining" ] && kill -TERM "$pid" 2>/dev/null
) >/dev/null 2>&1 &

exit 0
