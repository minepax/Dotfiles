--####################
--## LOOK AND FEEL ###
--####################

hl.config({
	general = {
		gaps_in = 6,
		gaps_out = 12,
		border_size = 1,
		col = {
			active_border = "rgba(666666ff)",
			inactive_border = "rgba(00000000)",
		},
		allow_tearing = true,
		layout = "dwindle",
	},
	decoration = {
		rounding = 12,
		rounding_power = 4,
		active_opacity = 1.0,
		inactive_opacity = 1.0,
		shadow = {
			enabled = true,
			range = 12,
			render_power = 2,
			color = "rgba(080808aa)",
		},
		blur = {
			enabled = true,
			size = 8,
			passes = 3,
			new_optimizations = true,
			ignore_opacity = true,
			noise = 0.05,
			contrast = 1.0,
			brightness = 0.5,
			popups = false,
			popups_ignorealpha = 0.01,
			xray = false,
		},
	},
})
