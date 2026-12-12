local menu = os.getenv("HOME") .. "/.config/dotfiles/linux/features/power/menu.sh"
hl.bind("SUPER + Escape", hl.dsp.exec_cmd(menu), { description = "Power menu" })
