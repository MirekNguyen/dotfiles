hl.on("hyprland.start", function()
    hl.exec_cmd("pkill -f '^bash .*start-waybar.sh'; pkill -x waybar; bash ~/.config/dotfiles/linux/features/waybar/start-waybar.sh")
end)

hl.layer_rule({
    name         = "waybar-glass",
    match        = { namespace = "^waybar$" },
    blur         = true,
    ignore_alpha = 0.2,
})
