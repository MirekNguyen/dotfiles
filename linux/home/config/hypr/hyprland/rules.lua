--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

-- Example window rules that are useful

local suppressMaximizeRule = hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

hl.window_rule({
    name = "follow-browser-links",
    match = { class = "^helium$" },
    focus_on_activate = true,
})

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

-- Layer rules also return a handle.
-- local overlayLayerRule = hl.layer_rule({
--     name  = "no-anim-overlay",
--     match = { namespace = "^my-overlay$" },
--     no_anim = true,
-- })
-- overlayLayerRule:set_enabled(false)

-- Games and fullscreen video keep the screen on. Controller input does not
-- count as activity to hypridle, so without this a long cutscene or a game
-- played on a pad would get the display turned off.
hl.window_rule({
    name  = "idle-inhibit-fullscreen",
    match = { class = ".*" },

    idle_inhibit = "fullscreen",
})

-- App -> workspace assignments, ported from config/aerospace/aerospace.toml.
-- Same numbering as on macOS so muscle memory carries over:
--   1 browser   2 terminal   3 comms/office   4 meetings   5 media   6 games
--
-- Matching is on the window class (`hyprctl clients` shows it), anchored and
-- case-insensitive where apps are inconsistent -- Spotify reports "Spotify"
-- even though its .desktop file says StartupWMClass=spotify.
--
-- Only apps installed here are active; the rest are left commented with their
-- likely Linux class so they can be switched on after installing.
local appWorkspaces = {
    { ws = 1, class = "^(helium)$" },
    { ws = 2, class = "^(kitty)$" },
    { ws = 3, class = "^cz\\.viceverse\\.serein$" },
    { ws = 3, class = "^(org\\.telegram\\.desktop)$" },
    { ws = 4, class = "^(teams-for-linux)$" },
    { ws = 5, class = "^([Ss]potify)$" },
    { ws = 5, class = "^(mpv)$" },
    { ws = 6, class = "^([Ss]team)$" },
    { ws = 6, class = "^(net.nullsum.JelliumDesktop)$" },  -- macOS: Jellyfin
    -- { ws = 1, class = "^(zen)$" },
    -- { ws = 3, class = "^(org.telegram.desktop)$" },
    -- { ws = 3, class = "^(thunderbird)$" },     -- macOS: Mail/Outlook
    -- { ws = 3, class = "^(jetbrains-phpstorm)$" },
    -- { ws = 5, class = "^(com.moonlight_stream.Moonlight)$" },
}

for _, rule in ipairs(appWorkspaces) do
    hl.window_rule({
        name  = "ws" .. rule.ws .. "-" .. rule.class:gsub("[^%w]", ""),
        match = { class = rule.class },

        -- AeroSpace moves the window *and* follows it, which is what the
        -- plain (non-silent) form does too.
        workspace = tostring(rule.ws),
    })
end

-- Steam games inherit their own classes (steam_app_NNNN), so they land on
-- whatever workspace is active -- usually 6, since Steam is launched from there.

-- Hyprland-run windowrule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})
