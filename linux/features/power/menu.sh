#!/usr/bin/env bash
set -eu

menu() {
    rofi -dmenu -i -no-custom -theme-str 'window { location: center; anchor: center; y-offset: 0; width: 320px; border-radius: 17px; }
        mainbox { children: [ textbox-title, listview ]; }
        textbox-title { expand: false; font: "Adwaita Sans Bold 13"; horizontal-align: 0.5; padding: 6px; }
        listview { require-input: false; lines: 4; spacing: 6px; }
        element { children: [ element-text ]; background-color: @bg-input; border: 0; border-radius: 12px; }
        element-text { horizontal-align: 0.5; }' \
        -theme-str "textbox-title { str: \"$1\"; } window { height: ${2}px; }"
}

action=$(printf '%s\n' 'Lock Screen' Sleep Restart 'Shut Down' | menu Power 254) || exit 0
case "$action" in
    'Lock Screen') exec loginctl lock-session ;;
    Sleep) command=suspend ;;
    Restart) command=reboot ;;
    'Shut Down') command=poweroff ;;
    *) exit 0 ;;
esac

answer=$(printf '%s\n' Cancel "$action" | menu "$action?" 166) || exit 0
[[ $answer == "$action" ]] || exit 0
if [[ -e $XDG_RUNTIME_DIR/sunshine-streaming || -e $XDG_RUNTIME_DIR/sunshine-switching ]]; then
    notify-send "Moonlight session active" "End the stream before choosing $action."
    exit 1
fi
exec systemctl "$command"
