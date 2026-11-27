local apps = require("modules.apps")

hl.on("hyprland.start", function()
	-- Wallpaper daemon
	hl.exec_cmd("awww init || awww-daemon &")

	-- Quickshell
	hl.exec_cmd(apps.bar)
	hl.exec_cmd("hypridle")

	-- Clipboard history
	hl.exec_cmd("wl-paste --type text --watch cliphist store &")
	hl.exec_cmd("wl-paste --type image --watch cliphist store &")
end)
