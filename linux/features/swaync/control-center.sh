#!/usr/bin/env bash
set -uo pipefail

on=${SWAYNC_TOGGLE_STATE:-false}
s=$(dirname "$(readlink -f "$0")")

case "$1 $2" in
  "wifi get")       [ "$(nmcli radio wifi)" = enabled ] && echo true || echo false ;;
  "wifi set")       nmcli radio wifi "$([ "$on" = true ] && echo on || echo off)" ;;
  "bluetooth get")  bluetoothctl show | grep -q "Powered: yes" && echo true || echo false ;;
  "bluetooth set")  bluetoothctl power "$([ "$on" = true ] && echo on || echo off)" ;;
  "dark get")       [ "$(darkman get)" = dark ] && echo true || echo false ;;
  "dark set")       darkman set "$([ "$on" = true ] && echo dark || echo light)" ;;
  "record get")     pgrep -f '^gpu-screen-recorder' >/dev/null && echo true || echo false ;;
  "record set")     swaync-client -cp; setsid "$s/../capture/screen-record.sh" screen >/dev/null 2>&1 & ;;
  "night get") "$s/../display/night-shift.sh" get ;;
  "night set") "$s/../display/night-shift.sh" "$on" ;;
esac
