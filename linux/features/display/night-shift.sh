#!/bin/sh

case "$1" in
  get) pgrep -x hyprsunset >/dev/null && echo true || echo false ;;
  dark|true)
    pgrep -x hyprsunset >/dev/null || hyprctl dispatch 'hl.dsp.exec_cmd("hyprsunset -t 4500")'
    ;;
  light|false) pkill -x hyprsunset || true ;;
esac
