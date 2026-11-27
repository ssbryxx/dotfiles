local home = os.getenv("HOME")

hl.config({
	general = {
		gaps_in = 5,
		gaps_out = 9,
		border_size = 2,
		col = {
			active_border = { colors = { "rgba(fe8019ee)" }, angle = 0 },
			inactive_border = "rgba(3c3836aa)",
		},
		resize_on_border = false,
		allow_tearing = false,
		layout = "dwindle",
	},

	decoration = {
		rounding = 10,
		rounding_power = 10,
		active_opacity = 1.0,
		inactive_opacity = 1.0,

		-- Résolution du chemin absolu pour le shader CRT :
		screen_shader = home .. "/.config/hypr/shaders/crt_advanced.frag",

		shadow = {
			enabled = true,
			range = 19,
			render_power = 4,
			color = "rgba(1a1a1aee)",
		},

		blur = {
			enabled = true,
			size = 3,
			passes = 2,
			vibrancy = 0.1696,
		},
	},

	-- Curseur
	cursor = {
		no_hardware_cursors = false,
	},

	misc = {
		force_default_wallpaper = 0,
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
	},
})

-- Charge le thème couleurs si disponible
local ok = pcall(function()
	local theme_path = home .. "/.config/themes/current/hypr/colors.lua"
	local f = io.open(theme_path, "r")
	if f then
		f:close()
		dofile(theme_path)
	end
end)
