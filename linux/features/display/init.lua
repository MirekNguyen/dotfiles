local scale = 2

hl.monitor({
    output   = "",
    mode     = "3840x2160@240",
    position = "auto",
    scale    = tostring(scale),
})

hl.config({
    xwayland = {
        force_zero_scaling = true,
    },
    render = {
        cm_auto_hdr       = 0,
        send_content_type = false,
    },
})

hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")

hl.on("hyprland.start", function()
    hl.exec_cmd("pkill -x xsettingsd; " .. os.getenv("HOME") ..
        "/.config/dotfiles/linux/features/display/xwayland-scale.sh " .. tostring(scale))
end)

hl.env("STEAM_FORCE_DESKTOPUI_SCALING", tostring(scale))

local brightness = os.getenv("HOME") .. "/.config/dotfiles/linux/features/display/brightness.sh"
for key, dir in pairs({ XF86MonBrightnessUp = "up", XF86Launch6 = "up",
                        XF86MonBrightnessDown = "down", XF86Launch5 = "down" }) do
    hl.bind(key, hl.dsp.exec_cmd(brightness .. " " .. dir), { locked = true })
    hl.bind(key, hl.dsp.exec_cmd("pkill -f 'brightness.sh " .. dir .. "'"), { locked = true, release = true })
end

return { scale = scale }
