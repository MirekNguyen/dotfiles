-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Scaling. Native Wayland apps are scaled by Hyprland and always come out
-- right, so every toolkit that can is pushed to Wayland: Electron, and Qt
-- (falling back to X11 only when the Wayland plugin is missing).
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")

-- What is left runs on XWayland, which misc.lua gives full-resolution surfaces
-- (force_zero_scaling) so nothing is upscaled and soft. Such apps have to scale
-- themselves; many AppImages force X11 on purpose. They are told the scale
-- through X11's own settings (Xft.dpi and XSETTINGS), which every toolkit
-- reads, rather than one variable per toolkit. See linux/scripts/xwayland-scale.sh.
-- Not GDK_SCALE: on top of XSETTINGS it doubled GTK's text on X11.
local scale = require("hyprland.monitors").scale
hl.on("hyprland.start", function()
    hl.exec_cmd("pkill -x xsettingsd; " .. os.getenv("HOME") ..
        "/.config/dotfiles/linux/scripts/xwayland-scale.sh " .. tostring(scale))
end)

-- Vietnamese input (Fcitx5, see linux/scripts/input-source.sh), set up as the
-- Fcitx guide says for wlroots compositors. GTK3/4 and most native Wayland
-- apps use the text-input protocol and need nothing; GTK on X11 gets the
-- module through XSETTINGS (linux/scripts/xwayland-scale.sh), not
-- GTK_IM_MODULE, which would also apply on Wayland.
hl.env("XMODIFIERS", "@im=fcitx")
hl.env("QT_IM_MODULE", "fcitx")
hl.env("QT_IM_MODULES", "wayland;fcitx;ibus")
hl.env("SDL_IM_MODULE", "fcitx")

-- Steam's UI is an embedded Chromium that reads none of the above, only its
-- own variable. Set here rather than in a launcher so it applies however Steam
-- is started (dock, launcher, steam:// links, autostart).
hl.env("STEAM_FORCE_DESKTOPUI_SCALING", tostring(scale))
