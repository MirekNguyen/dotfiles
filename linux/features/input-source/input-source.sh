#!/usr/bin/env bash
# Vietnamese uses Unikey over the US layout.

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
