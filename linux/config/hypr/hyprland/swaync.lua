hl.on("hyprland.start", function()
    hl.exec_cmd("systemctl --user restart swaync")
end)

hl.layer_rule({
    name         = "swaync-cc-glass",
    match        = { namespace = "^swaync-control-center$" },
    blur         = true,
    ignore_alpha = 0.2,
})

hl.layer_rule({
    name         = "swaync-notifications-glass",
    match        = { namespace = "^swaync-notification-window$" },
    blur         = true,
    ignore_alpha = 0.2,
})
