hl.on("hyprland.start", function()
    hl.exec_cmd("pkill -f '^python3 .*controller-buttons.py'; python3 " .. os.getenv("HOME") ..
        "/.config/dotfiles/linux/scripts/controller-buttons.py")
end)
