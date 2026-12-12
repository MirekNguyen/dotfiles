hl.on("hyprland.start", function()
    hl.exec_cmd("pkill -x xremap; xremap --watch=device,config " ..
        os.getenv("HOME") .. "/.config/dotfiles/linux/features/shortcuts/config.yml")
end)

hl.bind("SUPER + Q", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/dotfiles/linux/features/shortcuts/quit-app.sh"))
