local scale = require("features.display").scale

-- Recreate the dummy output when switching between mirror and stream.
local runtime = os.getenv("XDG_RUNTIME_DIR")
local switching = io.open(runtime .. "/sunshine-switching")
local streaming = io.open(runtime .. "/sunshine-streaming")
if switching then
    switching:close()
    if streaming then streaming:close() end
    hl.monitor({ output = "HDMI-A-1", disabled = true })
elseif streaming then
    streaming:close()
    hl.monitor({ output = "DP-1", disabled = true })
    hl.monitor({ output = "HDMI-A-1", mode = "3840x2160@60", position = "auto", scale = tostring(scale) })
else
    hl.monitor({ output = "HDMI-A-1", mode = "3840x2160@60", position = "auto", scale = tostring(scale), mirror = "DP-1" })
end

hl.on("hyprland.start", function()
    local sunshine = os.getenv("HOME") .. "/.config/dotfiles/linux/features/sunshine"
    hl.exec_cmd("command -v sunshine >/dev/null && { pkill -f '^bash .*sunshine/run.sh'; pkill -x sunshine; " ..
        sunshine .. "/run.sh; }")
    hl.exec_cmd("command -v sunshine >/dev/null && { pkill -f '^bash .*sunshine/watch.sh'; " ..
        sunshine .. "/watch.sh; }")
end)
