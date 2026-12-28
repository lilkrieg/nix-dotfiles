hl.on("hyprland.start", function()
	hl.exec_cmd("mkdir -p \"$HOME/Pictures/Screenshots\"")
	hl.exec_cmd("$HOME/.local/bin/start-wallpaper")
	hl.exec_cmd("noctalia")
	hl.exec_cmd("waybar")
	hl.exec_cmd("dunst")
	hl.exec_cmd("nm-applet --indicator")
	hl.exec_cmd("$HOME/.local/bin/polkit-agent")
	hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=Hyprland")
	hl.exec_cmd([[
        swayidle -w \
            timeout 1200 'swaylock -f -c 0d0d0d' \
            timeout 1500 'hyprctl dispatch dpms off' \
            resume 'hyprctl dispatch dpms on' \
            before-sleep 'swaylock -f -c 0d0d0d'
    ]])
end)
