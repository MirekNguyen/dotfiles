hl.env("XMODIFIERS", "@im=fcitx")
hl.env("QT_IM_MODULE", "fcitx")
hl.env("QT_IM_MODULES", "wayland;fcitx;ibus")
hl.env("SDL_IM_MODULE", "fcitx")

hl.config({
    input = {
        kb_layout  = "us,cz",
        kb_variant = ",qwerty",
    },
})

hl.on("hyprland.start", function()
    hl.exec_cmd("fcitx5 -d --replace --disable notificationitem")
end)

hl.bind("CTRL + SPACE", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/dotfiles/linux/features/input-source/input-source.sh next"))
