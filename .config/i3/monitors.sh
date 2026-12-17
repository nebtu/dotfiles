#!/usr/bin/env bash
# Monitor layout: use the external HDMI monitor alone when it's connected,
# otherwise fall back to the laptop panel. Run from i3 via exec_always, so
# it re-applies on every i3 start/reload (Mod4+Shift+r) — e.g. after plugging
# the monitor in or out.

if xrandr --query | grep -q '^HDMI-1 connected'; then
	# Laptop HDMI is 1.4: 4K is limited to 30 Hz (1080p60 is the alternative:
	# --mode 1920x1080 --rate 60).
	# Alt: xrandr --output HDMI-1 --primary --mode 1920x1080 --rate 60 \
	xrandr --output HDMI-1 --primary --mode 3840x2160 --rate 30 \
	       --set "Broadcast RGB" "Full" \
	       --output eDP-1 --off
else
	xrandr --output eDP-1 --primary --auto \
	       --output HDMI-1 --off
fi

# Re-apply wallpaper and bars after the layout change (order matters: polybar
# reads the active outputs).
feh --no-fehbg --bg-scale "$HOME/.config/bgimg/forest-ch.jpg"
"$HOME/.config/polybar/launch.sh"
