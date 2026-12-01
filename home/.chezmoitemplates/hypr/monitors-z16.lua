-- █▀▄▀█ █▀█ █▄░█ █ ▀█▀ █▀█ █▀█ █▀
-- █░▀░█ █▄█ █░▀█ █ ░█░ █▄█ █▀▄ ▄█
--
-- Why: the outputs of the MSI Creator Z16 and its Samsung G5, and which
-- workspace lives where. Modes must match `hyprctl monitors all`
-- (availableModes). An output stuck after a reload: unplug and replug it.

-- ── Laptop panel · eDP-1 · Intel iGPU ─────────────────────────────────────
-- By name: the only eDP connector, so its number never changes.
hl.monitor({
	output = "eDP-1",
	mode = "2560x1600@60.04", -- 60 Hz saves ~1.6 W; the G5 is the gaming screen
	position = "0x0",
	scale = 1.666667, -- must divide the panel cleanly: 1536x960 logical (1.7 is rejected)
	bitdepth = 8,
	cm = "srgb",
	vrr = 0, -- VRR made this panel flicker
})

-- ── External · Samsung Odyssey G5 · NVIDIA dGPU ───────────────────────────
-- By description (with its serial): the DP connector's number changes per
-- boot (DP-2 or DP-4). A missed rule left HDR on auto and turned the screen pink.
hl.monitor({
	output = "desc:Samsung Electric Company Odyssey G5 HK2Y200088",
	mode = "2560x1440@164.84", -- the top mode; there is no 144 Hz
	position = "1536x0", -- right of eDP-1's logical width (2560 / 1.666667)
	scale = 1,
	bitdepth = 8,
	cm = "srgb",
	-- Pink-screen fix: on auto (0) the driver sends HDR metadata while Hyprland
	-- renders SDR, commits fail and the picture turns pink. -1 = off.
	supports_hdr = -1,
	supports_wide_color = -1,
	vrr = 0, -- VRR blanked this output
})

-- ── Workspace placement ───────────────────────────────────────────────────
-- Workspace 1 starts on the laptop panel; the rest open where you are
-- (persistent ones all piled onto one monitor at login).
hl.workspace_rule({ workspace = "1", monitor = "eDP-1", default = true })
