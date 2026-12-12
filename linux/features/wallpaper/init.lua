hl.on("hyprland.start", function()
    hl.exec_cmd("pkill -x awww-daemon; awww-daemon")
    hl.exec_cmd("pkill -f '^bash .*wallpaper.sh rotate'; " .. os.getenv("HOME") .. "/.config/dotfiles/linux/features/wallpaper/wallpaper.sh rotate")
end)
