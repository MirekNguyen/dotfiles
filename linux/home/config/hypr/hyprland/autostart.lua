hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY DISPLAY HYPRLAND_INSTANCE_SIGNATURE XDG_CURRENT_DESKTOP " ..
        "QT_QPA_PLATFORM ELECTRON_OZONE_PLATFORM_HINT STEAM_FORCE_DESKTOPUI_SCALING " ..
        "XMODIFIERS QT_IM_MODULE QT_IM_MODULES SDL_IM_MODULE && systemctl --user restart darkman")
    hl.exec_cmd("pkill -x hypridle; hypridle -c ~/.config/hypr/hypridle/hypridle.conf")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("pkill -f '^/usr/lib/evolution-data-server/evolution-alarm-notify'; /usr/lib/evolution-data-server/evolution-alarm-notify")
end)
