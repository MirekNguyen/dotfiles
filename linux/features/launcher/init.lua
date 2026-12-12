hl.on("hyprland.start", function()
    hl.exec_cmd("pkill -x wl-clip-persist; wl-clip-persist --clipboard regular")
    hl.exec_cmd("pkill -f '^wl-paste --watch cliphist'; wl-paste --watch cliphist store")
end)

local launcher = os.getenv("HOME") .. "/.config/dotfiles/linux/features/launcher/rofi-toggle.sh"
hl.bind("ALT + R", hl.dsp.exec_cmd(launcher))
hl.bind("SUPER" .. " + SPACE", hl.dsp.exec_cmd(launcher))
hl.bind("SUPER + ALT + SHIFT + C", hl.dsp.exec_cmd(launcher .. " clipboard"))
hl.bind("SUPER + ALT + SPACE", hl.dsp.exec_cmd(launcher .. " calc"))
hl.bind("SUPER + ALT + SHIFT + W", hl.dsp.exec_cmd(launcher .. " wallpaper"))

hl.layer_rule({
    name         = "rofi-glass",
    match        = { namespace = "^rofi$" },
    blur         = true,
    ignore_alpha = 0.2,
    no_anim      = true,
})
