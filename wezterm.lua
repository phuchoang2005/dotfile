local wezterm = require("wezterm")

local config = wezterm.config_builder()

----------------------------------------------------------
-- Window
----------------------------------------------------------
config.window_padding = {
	left = 12,
	right = 12,
	top = 12,
	bottom = 12,
}

config.window_background_opacity = 0.7
config.macos_window_background_blur = 20 -- tương đương blur = true

-- decorations = "Buttonless"
config.window_decorations = "RESIZE"

-- Option key acts as Alt
config.send_composed_key_when_left_alt_is_pressed = false
config.send_composed_key_when_right_alt_is_pressed = false

----------------------------------------------------------
-- Scrollback
----------------------------------------------------------
config.scrollback_lines = 10000

----------------------------------------------------------
-- Font
----------------------------------------------------------
config.font = wezterm.font_with_fallback({
	{
		family = "PlemolJP Console NF",
		style = "Oblique",
	},
})

config.font_size = 18

----------------------------------------------------------
-- Line height & character spacing
----------------------------------------------------------
-- Alacritty:
-- offset.y = 2
--
-- WezTerm không hỗ trợ font offset trực tiếp.
-- Có thể dùng line_height để tạo cảm giác tương tự.

-- config.line_height = 1.1
-- config.cell_width = 1.0

----------------------------------------------------------
-- Environment
----------------------------------------------------------
config.set_environment_variables = {
	TERM = "xterm-256color",
}

----------------------------------------------------------
-- Mouse
----------------------------------------------------------
-- Disable wheel scrolling

config.disable_default_mouse_bindings = false

config.mouse_bindings = {
	{
		event = { Down = { streak = 1, button = { WheelDown = 1 } } },
		mods = "NONE",
		action = wezterm.action.DisableDefaultAssignment,
	},
}

config.enable_tab_bar = false
config.hide_tab_bar_if_only_one_tab = true

config.window_close_confirmation = "NeverPrompt"

config.native_macos_fullscreen_mode = true

config.adjust_window_size_when_changing_font_size = false

config.use_fancy_tab_bar = false

config.audible_bell = "Disabled"

config.animation_fps = 120
config.max_fps = 120

--- Cancel all wezterm's shortcut

config.disable_default_key_bindings = true

config.keys = {}
config.key_tables = {}
config.mouse_bindings = {}

config.keys = {
	{
		key = "c",
		mods = "CMD",
		action = wezterm.action.CopyTo("Clipboard"),
	},
	{
		key = "v",
		mods = "CMD",
		action = wezterm.action.PasteFrom("Clipboard"),
	},
	{
		key = "=",
		mods = "CMD",
		action = wezterm.action.IncreaseFontSize,
	},
	{
		key = "-",
		mods = "CMD",
		action = wezterm.action.DecreaseFontSize,
	},
	{
		key = "0",
		mods = "CMD",
		action = wezterm.action.ResetFontSize,
	},
}

return config
