#!/usr/bin/env bash

here="$(dirname "$(readlink -f "$0")")"
flag="$XDG_RUNTIME_DIR/sunshine-streaming"

# Wait for xremap so it sees Sunshine's virtual keyboard.
for _ in $(seq 50); do
  grep -q '^N: Name="xremap' /proc/bus/input/devices && break
  sleep 0.2
done

while true; do
  systemd-run --user --scope --quiet -p MemoryMax=6G -p MemorySwapMax=0 \
    sunshine "$here/sunshine.conf" file_apps="$here/apps.json"
  [ -e "$flag" ] && "$here/display.sh" desktop
  sleep 5
done
