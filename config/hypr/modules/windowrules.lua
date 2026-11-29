--#############################
--## WINDOWS AND WORKSPACES ###
--#############################

-- Suppress windows maximising
hl.window_rule({
	name = "suppress-maximize-events",
	match = {
		class = ".*",
	},
	suppress_event = "maximize",
})

-- Fix some dragging issues with XWayland
hl.window_rule({
	name = "fix-xwayland-drags",
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},
	no_focus = true,
	opaque = true,
	no_blur = true,
})

-- Hyprland-run windowrule
hl.window_rule({
	name = "move-hyprland-run",
	match = { class = "hyprland-run" },
	move = "20 monitor_h-120",
	float = true,
})

-- Float - Gnome Calculator
hl.window_rule({
	name = "gnome-calculator-float",
	match = { class = "^(org.gnome.Calculator)$" },
	float = true,
	center = true,
})

-- Float - Btop
hl.window_rule({
	name = "btop-float",
	match = { class = "^(btop_floating)$" },
	float = true,
	center = true,
})

-- Layer rules for Rofi
hl.layer_rule({
	match = { namespace = "rofi" },
	blur = true,
	ignore_alpha = 0.4,
	animation = "popin 75%",
})

-- Layer rules for Swaync
hl.layer_rule({
	match = { namespace = "swaync-control-center" },
	animation = "slide right",
	blur = true,
	ignore_alpha = 0.4,
})

hl.layer_rule({
	match = { namespace = "swaync-notification-window" },
	animation = "slide right",
	blur = true,
	ignore_alpha = 0.4,
})

-- Layer rules for SwayOSD
hl.layer_rule({
	match = { namespace = "swayosd" },
	animation = "popin 75%",
	blur = true,
	ignore_alpha = 0.4,
})
