hl.on("hyprland.start", function()
    local noGtkBlur = "GDK_WAYLAND_DISABLE=ext_background_effect_manager_v1 "
    hl.exec_cmd("pkill -x swayosd-server; " .. noGtkBlur .. "swayosd-server --config ~/.config/dotfiles/linux/features/swayosd/config.toml --style ~/.config/dotfiles/linux/features/swayosd/style.css")
end)

hl.layer_rule({
    name         = "swayosd-glass",
    match        = { namespace = "^swayosd$" },
    blur         = true,
    ignore_alpha = 0.2,
})
