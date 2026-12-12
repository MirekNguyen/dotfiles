hl.on("hyprland.start", function()
    hl.exec_cmd("pkill -f '^qs -p .*/linux/features/dock'; qs -p " .. os.getenv("HOME") ..
        "/.config/dotfiles/linux/features/dock")
    hl.exec_cmd("pkill -f '^nwg-dock-hyprland'; XDG_DATA_DIRS=" .. os.getenv("HOME") ..
        "/.config/dotfiles/linux/home/config/nwg-dock-hyprland/data:${XDG_DATA_DIRS:-/usr/local/share:/usr/share} " ..
        "nwg-dock-hyprland -d -hl top -i 84 -mb 12 -nolauncher")
end)

hl.layer_rule({
    name         = "nwg-dock-glass",
    match        = { namespace = "^nwg-dock$" },
    blur         = true,
    ignore_alpha = 0.2,
})

hl.layer_rule({
    name         = "window-actions-glass",
    match        = { namespace = "^window-actions$" },
    blur         = true,
    ignore_alpha = 0.2,
    no_anim      = true,
})
