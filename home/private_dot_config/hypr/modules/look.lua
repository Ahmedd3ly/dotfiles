-- █░░ █▀█ █▀█ █▄▀
-- █▄▄ █▄█ █▄█ █░█
--
-- Why: the static look, from HyDE's Catppuccin Mocha theme plus the HyDE
-- defaults it ran on. Blur costs the most battery (size 6, 3 passes on every
-- translucent window); try 2 passes if the iGPU runs hot.

-- matugen writes modules/palette.lua (opacity, per theme) and accents.lua
-- (border colours, from the wallpaper); while either is missing or broken,
-- the Mocha values below apply.
local okp, palette = pcall(require, 'modules.palette')
if not okp or type(palette) ~= 'table' then
    palette = { opacity_active = 0.90, opacity_inactive = 0.75 }
end

local ok, accent = pcall(require, 'modules.accents')
if not ok or type(accent) ~= 'table' then
    accent = {
        active   = { colors = { "rgba(cba6f7ff)", "rgba(f5e0dcff)" }, angle = 45 }, -- mauve -> rosewater
        inactive = { colors = { "rgba(b4befecc)", "rgba(6c7086cc)" }, angle = 45 }, -- lavender -> overlay0
    }
end

hl.config({
    general = {
        gaps_in     = 5,   -- theme uses 3/8; kept the roomier 5/20
        gaps_out    = 20,
        border_size = 2,

        col = {
            active_border   = accent.active,
            inactive_border = accent.inactive,
        },

        resize_on_border = true,  -- drag window edges to resize
        allow_tearing    = false,
        layout           = "dwindle",

        snap = {                  -- floating windows snap to edges and each other
            enabled      = true,
            respect_gaps = true,
        },
    },

    decoration = {
        rounding       = 10,
        rounding_power = 2,

        active_opacity     = palette.opacity_active,   -- HyDE's see-through look; blur fills the gap
        inactive_opacity   = palette.opacity_inactive, -- Mocha 0.90 / 0.75
        fullscreen_opacity = 1,
        dim_special        = 0.3,  -- dim the desktop behind a scratchpad

        shadow = {
            enabled = false,       -- theme: flat, no shadows
        },

        blur = {
            enabled           = true,
            size              = 6,
            passes            = 3,
            new_optimizations = true,
            ignore_opacity    = true,  -- blur behind translucent windows too
            xray              = false,
            special           = true,  -- blur behind the scratchpad
        },
    },

    animations = {
        enabled = true, -- the preset: modules/animations.lua
    },

    dwindle = {
        preserve_split = true,
    },

    misc = {
        force_default_wallpaper  = 0,    -- awww owns the wallpaper
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        allow_session_lock_restore = true, -- a crashed hyprlock can be relaunched (see hyprlock.conf)
    },

    layers = {
        -- new top layers (notifications, rofi) may appear over a fullscreen window
        allow_new_top_layers_over_existing_fullscreen = true,
    },
})
