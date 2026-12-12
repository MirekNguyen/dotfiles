hl.on("hyprland.start", function()
    hl.exec_cmd("pkill -x xremap; xremap --watch=device,config " ..
        os.getenv("HOME") .. "/.config/dotfiles/linux/xremap/config.yml")
    hl.exec_cmd("pkill -x awww-daemon; awww-daemon")
    hl.exec_cmd("pkill -f '^bash .*wallpaper.sh rotate'; " .. os.getenv("HOME") .. "/.config/dotfiles/linux/scripts/wallpaper.sh rotate")
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY DISPLAY HYPRLAND_INSTANCE_SIGNATURE XDG_CURRENT_DESKTOP " ..
        "QT_QPA_PLATFORM ELECTRON_OZONE_PLATFORM_HINT STEAM_FORCE_DESKTOPUI_SCALING " ..
        "XMODIFIERS QT_IM_MODULE QT_IM_MODULES SDL_IM_MODULE && systemctl --user restart darkman")
    hl.exec_cmd("pkill -f '^wl-paste --watch cliphist'; wl-paste --watch cliphist store")
    hl.exec_cmd("pkill -x hypridle; hypridle -c ~/.config/hypr/hypridle/hypridle.conf")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("pkill -f '^/usr/lib/evolution-data-server/evolution-alarm-notify'; /usr/lib/evolution-data-server/evolution-alarm-notify")
end)
