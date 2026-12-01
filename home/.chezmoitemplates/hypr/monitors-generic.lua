-- █▀▄▀█ █▀█ █▄░█ █ ▀█▀ █▀█ █▀█ █▀
-- █░▀░█ █▄█ █░▀█ █ ░█░ █▄█ █▀▄ ▄█
--
-- Why: outputs on any other machine: each at its preferred mode, placed and
-- scaled automatically (Hyprland's own default). For fixed modes, copy
-- monitors-z16.lua: modes from `hyprctl monitors all`, externals by description.

hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = "auto",
})
