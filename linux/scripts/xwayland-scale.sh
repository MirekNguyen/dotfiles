#!/usr/bin/env bash
# xwayland-scale.sh SCALE - tell X11 apps the monitor scale, the way GNOME and
# KDE do. Started from hypr/hyprland/env.lua with the scale from monitors.lua.
#
# xwayland.force_zero_scaling (misc.lua) gives X11 apps full-resolution
# surfaces, so each must scale itself. X11 has two standard places for that:
#   Xft.dpi    X resource: Qt, Tk, SDL, GLFW, winit, Xft fonts
#   XSETTINGS  xsettingsd: GTK window scale, plus the unscaled DPI so GTK text
#              isn't scaled twice; Chromium/Electron on X11 read it via GTK
#              (also the Fcitx input module for GTK on X11, input-source.sh)
# Checked on XWayland at scale 2: GTK3, GTK4, Qt 6 (xcb), Chromium, winit and
# Tk all matched their Wayland size.

scale=${1:-1}
dpi=$(awk -v s="$scale" 'BEGIN { printf "%d", 96 * s + 0.5 }')
window=$(awk -v s="$scale" 'BEGIN { printf "%d", s }')   # GTK takes integers only

# XWayland may still be starting.
for _ in $(seq 50); do
  xprop -root -f RESOURCE_MANAGER 8s -set RESOURCE_MANAGER "$(printf 'Xft.dpi:\t%s' "$dpi")" 2>/dev/null && break
  sleep 0.2
done

conf="$XDG_RUNTIME_DIR/xsettingsd.conf"
cat > "$conf" <<EOF
Xft/DPI $((dpi * 1024))
Gdk/WindowScalingFactor $window
Gdk/UnscaledDPI $((dpi * 1024 / window))
Gtk/IMModule "fcitx"
EOF
exec xsettingsd -c "$conf"
