------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/

-- One scale for every monitor. env.lua derives the X11 apps' scale from it,
-- so changing it here is all that's needed.
local scale = 2

hl.monitor({
    output   = "",
    mode     = "3840x2160@240",
    position = "auto",
    scale    = tostring(scale),
})

-- HDMI-A-1 is a dummy plug used only for Sunshine. While streaming it is the
-- only monitor and DP-1 is off (linux/sunshine/display.sh toggles the flag
-- file and reloads). Otherwise it mirrors DP-1: the cursor can't wander onto
-- it, and it keeps a display active for Sunshine's KMS capture while DP-1 is
-- in DPMS off. With none active, Sunshine's check before each stream failed
-- and Moonlight got "503 Failed to initialize video capture/encoding".
-- A mirror turned straight into a normal monitor (or back) kept no wl_output:
-- the stream showed a broken screen. display.sh passes through "switching",
-- with the dummy plug off, so it is always added fresh.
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

return { scale = scale }
