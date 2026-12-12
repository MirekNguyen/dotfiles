local capture = os.getenv("HOME") .. "/.config/dotfiles/linux/features/capture/"
local shotFile = [[-o ~/Pictures/Screenshots -f "Screenshot $(date '+%Y-%m-%d at %H.%M.%S').png" --silent -- ]] .. capture .. "edit-notification.sh"
local function hyprshot(args)
    return hl.dsp.exec_cmd("hyprshot " .. args)
end
hl.bind("SUPER + SHIFT + 3", hyprshot("-m active -m output " .. shotFile))
hl.bind("SUPER + SHIFT + 4", hyprshot("-z -m region " .. shotFile))
hl.bind("SUPER + SHIFT + 5", hyprshot("-m active -m window " .. shotFile))
hl.bind("SUPER + CTRL + SHIFT + 3", hyprshot("-m active -m output --clipboard-only"))
hl.bind("SUPER + CTRL + SHIFT + 4", hyprshot("-z -m region --clipboard-only"))
hl.bind("SUPER + SHIFT + 6", hl.dsp.exec_cmd(capture .. "copy-text.sh"))
hl.bind("SUPER + SHIFT + 7", hl.dsp.exec_cmd("hyprpicker -a -n"))

local record = capture .. "screen-record.sh"
hl.bind("SUPER + SHIFT + R", hl.dsp.exec_cmd(record .. " region"))
hl.bind("SUPER + ALT + SHIFT + R", hl.dsp.exec_cmd(record .. " screen"))
