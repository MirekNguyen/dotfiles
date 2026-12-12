---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,

        -- Key repeat. Hyprland's defaults (600 ms / 25 per sec) make holding
        -- j/k in neovim feel sluggish. repeat_rate is repeats *per second*, so
        -- higher is faster -- inverted from macOS's KeyRepeat interval.
        --
        -- 200 ms is short enough to feel instant, but stays above the ~150 ms
        -- range where fast typing starts producing unintended double letters.
        -- 50/sec (20 ms apart) is fluid without overshooting the line you want.
        repeat_delay = 200,
        repeat_rate  = 50,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = false,
        },
    },
    -- Focusing a window from the dock would otherwise jump the pointer into it.
    cursor = {
        no_warps = true,
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

-- Example per-device config
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/ for more
hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})
