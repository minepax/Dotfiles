--##############
--## PLUGINS ###
--##############

if hl.plugin.hyprglass then
	local hg = hl.plugin.hyprglass

	hg.config({
		default_theme = "dark",
		default_preset = "mahesh",
		layers = { enabled = true },
	})

	-- Presets

	hg.preset("mahesh", {
        brightness = 1.0,
        tint_color = 0x12121266,
    	blur_strength = 1,
    	blur_iterations = 3,
    	refraction_strength = 1.0,
    	refraction_flow = 1.0,
    	refraction_spread = 5.0,
    	fresnel_strength = 0.0,
    	specular_strength = 1.0,
    	lens_distortion = 5.0,
	})

	-- Layer surfaces: each call whitelists the namespace and configures it

	hg.layer("waybar", { preset = "mahesh", mask_threshold = 0.05 })
    hg.layer("rofi", { preset = "mahesh", mask_threshold = 0.05 })
	hg.layer("quickshell", { preset = "mahesh", mask_threshold = 0.05 })
	hg.layer("swaync", { preset = "mahesh", mask_threshold = 0.05 })
	hg.layer("swaync-control-center", { preset = "mahesh", mask_threshold = 0.05 })
	hg.layer("swaync-notification-window", { preset = "mahesh", mask_threshold = 0.05 })
	hg.layer("swayosd", { preset = "mahesh", mask_threshold = 0.05 })
	hg.layer("debug-panel", { exclude = true })
end
