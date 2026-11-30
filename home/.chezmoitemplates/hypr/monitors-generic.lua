-- █▀▄▀█ █▀█ █▄░█ █ ▀█▀ █▀█ █▀█ █▀
-- █░▀░█ █▄█ █░▀█ █ ░█░ █▄█ █▀▄ ▄█
--
-- Why: one place for outputs and which workspace lives where.
-- Generic profile: every output at its preferred mode, placed and scaled
-- automatically (Hyprland's own default, /usr/share/hypr/hyprland.lua).
--
-- Editing rules:
--   - Modes must match `hyprctl monitors all` -> availableModes exactly.
--   - Match an external monitor by description, never by connector name.
--   - Check: hyprctl reload && hyprctl configerrors.

hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = "auto",
})
