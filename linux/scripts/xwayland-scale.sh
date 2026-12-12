#!/usr/bin/env bash
# GTK needs unscaled DPI to avoid scaling text twice.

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
EOF
if [[ $XMODIFIERS == @im=fcitx ]]; then
  echo 'Gtk/IMModule "fcitx"' >> "$conf"
fi
exec xsettingsd -c "$conf"
