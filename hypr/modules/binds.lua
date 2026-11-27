local apps = require("modules.apps")

local mainMod = "SUPER"

-- Gestion du Shader CRT
local home = os.getenv("HOME")
local crt_shader = home .. "/.config/hypr/shaders/crt_advanced.frag"
local is_crt_on = false

local function toggleCrtShader()
	if is_crt_on then
		hl.config({ decoration = { screen_shader = "" } })
		is_crt_on = false
	else
		hl.config({ decoration = { screen_shader = crt_shader } })
		is_crt_on = true
	end
end

-- Helper pour appeler Quickshell via global dispatch
local function qs(action)
	return hl.dsp.exec_cmd("hyprctl eval 'hl.dispatch(hl.dsp.global(\"quickshell:" .. action .. "\"))'")
end

-- Fenêtres
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd(apps.terminal))
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(apps.fileManager))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.layout("swapsplit"))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(apps.browser))

-- Shader CRT Toggle (Super + TAB)
hl.bind(mainMod .. " + TAB", toggleCrtShader)

-- Déplacer la fenêtre active avec Super + Shift + Flèches
hl.bind(mainMod .. " + SHIFT + left", hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + up", hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + down", hl.dsp.window.move({ direction = "down" }))

-- Quickshell surfaces
hl.bind(mainMod .. " + D", qs("launcher"))
hl.bind(mainMod .. " + N", qs("controlcenter"))
hl.bind(mainMod .. " + W", qs("wallpaper"))
hl.bind(mainMod .. " + L", qs("lockscreen"))
hl.bind(mainMod .. " + G", qs("gaming"))
hl.bind(mainMod .. " + X", qs("theme"))
hl.bind(mainMod .. " + Q", qs("power"))
hl.bind(mainMod .. " + SHIFT + G", qs("clipboard"))
hl.bind(mainMod .. " + T", qs("timer"))

-- Alt+Tab — déclenche via global et gère Tab/Shift+Tab dans Quickshell
--hl.bind("ALT + Tab",         qs("alttab"))
--hl.bind("ALT + SHIFT + Tab", qs("alttabprev"))

-- Focus
hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

-- Workspaces AZERTY
local workspaceKeys = {
	"ampersand",
	"eacute",
	"quotedbl",
	"apostrophe",
	"parenleft",
	"minus",
	"egrave",
	"underscore",
	"ccedilla",
	"agrave",
}
for i, key in ipairs(workspaceKeys) do
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Screenshot
hl.bind(mainMod .. " + SHIFT + Z", hl.dsp.exec_cmd("hyprshot -m region -o ~/Images/Screenshots"))
hl.bind("PRINT", hl.dsp.exec_cmd("hyprshot -m output -o ~/Images/Screenshots"))
hl.bind(mainMod .. " + PRINT", hl.dsp.exec_cmd("hyprshot -m window -o ~/Images/Screenshots"))

-- Media / Volume / Brightness
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
	{ locked = true, repeating = true }
)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

-- Quand le capot SE FERME
hl.bind("switch:on:Lid Switch", function()
	-- 1. Redéfinir le HDMI comme écran principal en (0,0)
	hl.dispatch(hl.dsp.exec_cmd("hyprctl keyword monitor HDMI-A-2,preferred,0x0,1"))
	-- 2. Déplacer le workspace 1 sur le HDMI avant de couper le laptop
	hl.dispatch(hl.dsp.exec_cmd("hyprctl dispatch moveworkspacetomonitor 1 HDMI-A-2"))
	-- 3. Désactiver l'écran du laptop
	hl.dispatch(hl.dsp.exec_cmd("hyprctl keyword monitor eDP-1,disable"))
	-- 4. Forcer le focus sur le workspace 1
	hl.dispatch(hl.dsp.exec_cmd("hyprctl dispatch workspace 1"))
	-- 5. Profil audio
	hl.dispatch(hl.dsp.exec_cmd("wpctl set-profile @DEFAULT_AUDIO_SINK@ output:hdmi-stereo+input:analog-stereo"))
end, { locked = true })

-- Quand le capot S'OUVRE
hl.bind("switch:off:Lid Switch", function()
	-- 1. Réactiver le laptop à l'origine (0,0)
	hl.dispatch(hl.dsp.exec_cmd("hyprctl keyword monitor eDP-1,preferred,0x0,1"))
	-- 2. Placer le HDMI à droite
	hl.dispatch(hl.dsp.exec_cmd("hyprctl keyword monitor HDMI-A-2,preferred,auto,1"))
	-- 3. Remettre le workspace 1 sur l'écran du laptop
	hl.dispatch(hl.dsp.exec_cmd("hyprctl dispatch moveworkspacetomonitor 1 eDP-1"))
	hl.dispatch(hl.dsp.exec_cmd("hyprctl dispatch workspace 1"))
	-- 4. Profil audio
	hl.dispatch(hl.dsp.exec_cmd("wpctl set-profile @DEFAULT_AUDIO_SINK@ output:analog-stereo+input:analog-stereo"))
end, { locked = true })

-- Input
hl.config({
	input = {
		kb_layout = "fr",
		kb_variant = "",
		kb_model = "",
		kb_options = "",
		kb_rules = "",
		follow_mouse = 1,
		sensitivity = 0,
		touchpad = { natural_scroll = false },
	},
})

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.device({ name = "2-synaptics-touchpad", sensitivity = -0.5 })
