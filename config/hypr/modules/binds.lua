--##################
--## KEYBINDINGS ###
--##################

local main_mods = { "SUPER", "ALT_L" }

local function dual_bind(key, action, opts)
  for _, mod in ipairs(main_mods) do
    hl.bind(mod .. " + " .. key, action, opts)
  end
end

-- General
dual_bind("Tab", hl.dsp.window.cycle_next({ next = true }))
dual_bind("Q", hl.dsp.window.close())
dual_bind("Return", hl.dsp.exec_cmd(terminal))
dual_bind("E", hl.dsp.exec_cmd(fileManager))
dual_bind("B", hl.dsp.exec_cmd(browser))
dual_bind("grave", hl.dsp.exec_cmd(systemMonitor))
hl.bind("ALT_L", hl.dsp.exec_cmd(appMenu), { release = true })
dual_bind("S", hl.dsp.exec_cmd(fileSearch))
dual_bind("C", hl.dsp.exec_cmd(calculator))
dual_bind("X", hl.dsp.exec_cmd(execScripts))
dual_bind("M", hl.dsp.exec_cmd(powerMenu))
dual_bind("P", hl.dsp.exec_cmd(displayManager))
dual_bind("SHIFT + P", hl.dsp.exec_cmd(powerProfilesManager))
dual_bind("Z", hl.dsp.exec_cmd("zeditor"))
dual_bind("L", hl.dsp.exec_cmd("hyprlock"))
dual_bind("A", hl.dsp.exec_cmd("swaync-client -t"))

-- Float or Fullscreen
dual_bind("SHIFT + F", hl.dsp.window.float({ action = "toggle" }))
dual_bind("F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))

-- Focus
dual_bind("left", hl.dsp.focus({ direction = "left" }))
dual_bind("right", hl.dsp.focus({ direction = "right" }))
dual_bind("up", hl.dsp.focus({ direction = "up" }))
dual_bind("down", hl.dsp.focus({ direction = "down" }))

-- Workspaces
dual_bind("1", hl.dsp.focus({ workspace = 1 }))
dual_bind("2", hl.dsp.focus({ workspace = 2 }))
dual_bind("3", hl.dsp.focus({ workspace = 3 }))
dual_bind("4", hl.dsp.focus({ workspace = 4 }))
dual_bind("5", hl.dsp.focus({ workspace = 5 }))
dual_bind("6", hl.dsp.focus({ workspace = 6 }))
dual_bind("7", hl.dsp.focus({ workspace = 7 }))
dual_bind("8", hl.dsp.focus({ workspace = 8 }))
dual_bind("9", hl.dsp.focus({ workspace = 9 }))
dual_bind("0", hl.dsp.focus({ workspace = 10 }))
dual_bind("ESCAPE", hl.dsp.workspace.toggle_special(""))

dual_bind("CTRL + left", hl.dsp.focus({ workspace = "e-1" }))
dual_bind("CTRL + right", hl.dsp.focus({ workspace = "e+1" }))

dual_bind("SHIFT + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
dual_bind("SHIFT + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

dual_bind("SHIFT + 1", hl.dsp.window.move({ workspace = 1 }))
dual_bind("SHIFT + 2", hl.dsp.window.move({ workspace = 2 }))
dual_bind("SHIFT + 3", hl.dsp.window.move({ workspace = 3 }))
dual_bind("SHIFT + 4", hl.dsp.window.move({ workspace = 4 }))
dual_bind("SHIFT + 5", hl.dsp.window.move({ workspace = 5 }))
dual_bind("SHIFT + 6", hl.dsp.window.move({ workspace = 6 }))
dual_bind("SHIFT + 7", hl.dsp.window.move({ workspace = 7 }))
dual_bind("SHIFT + 8", hl.dsp.window.move({ workspace = 8 }))
dual_bind("SHIFT + 9", hl.dsp.window.move({ workspace = 9 }))
dual_bind("SHIFT + 0", hl.dsp.window.move({ workspace = 10 }))
dual_bind("SHIFT + ESCAPE", hl.dsp.window.move({ workspace = "special" }))

dual_bind("SHIFT + left", hl.dsp.window.move({ direction = "l" }))
dual_bind("SHIFT + right", hl.dsp.window.move({ direction = "r" }))
dual_bind("SHIFT + up", hl.dsp.window.move({ direction = "u" }))
dual_bind("SHIFT + down", hl.dsp.window.move({ direction = "d" }))

dual_bind("SHIFT + CTRL + left", hl.dsp.window.move({ workspace = -1 }))
dual_bind("SHIFT + CTRL + right", hl.dsp.window.move({ workspace = "+1" }))

-- Windows
dual_bind("mouse:272", hl.dsp.window.drag())
dual_bind("mouse:273", hl.dsp.window.resize())

-- SwayOSD Volume and Mic Control
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("swayosd-client --output-volume raise"), { repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("swayosd-client --output-volume lower"), { repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle"))
hl.bind("XF86Launch6", hl.dsp.exec_cmd("swayosd-client --input-volume mute-toggle"))

-- Brightness Control
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("swayosd-client --brightness +10"), { repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("swayosd-client --brightness -10"), { repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("swayosd-client --playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("swayosd-client --playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("swayosd-client --playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("swayosd-client --playerctl previous"), { locked = true })

-- Screenshots for selection and screen respectively
dual_bind("SHIFT + S", hl.dsp.exec_cmd("grimblast --freeze save area - | swappy -f -"))
hl.bind("Print", hl.dsp.exec_cmd("grimblast save screen ~/Pictures/Screenshots/$(date +'%Y-%m-%d(%H-%M-%S)').png --notify"))

-- Custom Rofi CLipboard with images view
dual_bind(
	"V",
	hl.dsp.exec_cmd(
		"pkill rofi || rofi -modi clipboard:~/.local/bin/rofi-cliphist-img.sh -show clipboard -show-icons -theme-str 'mainbox { children: [ textbox-title, inputbar, listview ]; } textbox-title { content: \"Clipboard Manager\"; } element {orientation: horizontal; } element-text { vertical-align: 0.5; }'"
	)
)
