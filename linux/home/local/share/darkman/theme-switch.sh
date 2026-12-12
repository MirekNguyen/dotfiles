#!/usr/bin/env bash

set -uo pipefail

REPO="$HOME/.config/dotfiles"

mode="${1:-}"
case "$mode" in
  dark|light) ;;
  *) echo "usage: ${0##*/} dark|light (normally run by darkman)" >&2; exit 2 ;;
esac

"$REPO/linux/features/display/night-shift.sh" "$mode"

gsettings set org.gnome.desktop.interface color-scheme "prefer-$mode"

for gtk in gtk-3.0 gtk-4.0; do
  file="$HOME/.config/$gtk/settings.ini"
  if [[ ! -e $file || -L $file ]]; then
    mkdir -p "$HOME/.config/$gtk"
    ln -sfn "$REPO/linux/features/display/gtk/$gtk-$mode.ini" "$file"
  fi
done

ln -sfn "$REPO/linux/features/launcher/colors-$mode.rasi" "$HOME/.config/rofi/colors.rasi"
ln -sfn "colors-$mode.css" "$REPO/linux/home/config/waybar/colors.css"
ln -sfn "colors-$mode.css" "$REPO/linux/home/config/swaync/colors.css"

# SIGUSR2 kills Waybar before it installs its handler.
pkill -SIGUSR2 -x waybar --older 2 2>/dev/null

command -v swaync-client >/dev/null 2>&1 && swaync-client --reload-css >/dev/null 2>&1

pkill -x rofi 2>/dev/null

exit 0
