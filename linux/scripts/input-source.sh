#!/usr/bin/env bash
# input-source.sh [next|status] - the EN -> CZ -> VI input sources.
#
# EN and CZ are Hyprland keyboard layouts (hypr/hyprland/input.lua). VI is
# Fcitx5's Unikey engine on top of the EN layout (config/fcitx5): Fcitx can't
# switch layouts on Hyprland, so it only handles Vietnamese.
#   next    Ctrl+Space (keybinds.lua) and a click on the bar item
#   status  JSON for the bar item (waybar custom/input, refreshed by signal 8)

layout() {
  hyprctl devices -j | jq -r '.keyboards[] | select(.main) | .active_layout_index'
}

current() {
  if [ "$(fcitx5-remote)" = 2 ]; then echo VI
  elif [ "$(layout)" = 1 ]; then echo CZ
  else echo EN
  fi
}

case "${1:-status}" in
next)
  case "$(current)" in
  EN) hyprctl switchxkblayout all 1 >/dev/null ;;
  CZ) hyprctl switchxkblayout all 0 >/dev/null; fcitx5-remote -o ;;
  VI) fcitx5-remote -c ;;
  esac
  pkill -RTMIN+8 -x waybar
  ;;
status)
  case "$(current)" in
  EN) tip="English (US)" ;;
  CZ) tip="Czech (QWERTY)" ;;
  VI) tip="Vietnamese (Unikey VNI)" ;;
  esac
  printf '{"text": "%s", "tooltip": "%s"}\n' "$(current)" "$tip"
  ;;
esac
