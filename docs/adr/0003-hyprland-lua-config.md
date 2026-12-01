<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records why Hyprland is configured in Lua only, so no hyprlang file creeps back in.
-->
# 0003. Hyprland is configured in Lua only

- Status: accepted (as built; Hyprland 0.55+ Lua config)
- Related: 0027

## Context
Hyprland ships a Lua configuration API (`hl.*`) beside the older hyprlang
format. Many published configs still use hyprlang.

## Decision
`~/.config/hypr/hyprland.lua` only `require`s modules under `modules/`. Every key
and dispatcher is checked against `/usr/share/hypr/stubs/hl.meta.lua`.
Generated or optional modules (`accents.lua`, `palette.lua`,
`animation-choice.lua`, `gamemode-state.lua`) are loaded with `pcall(require, …)`
and a fallback, so a missing file never breaks the config.
The hypr ecosystem tools (hyprlock, hypridle, hyprsunset) keep hyprlang: the
Lua API is Hyprland's alone.

## Consequences
- Logic (game mode, presets, per-host monitors) is plain Lua, not string templating.
- The API is young: `sysupdate` snapshots before a Hyprland-stack update (2263f24),
  and every change is checked with `hyprctl reload && hyprctl configerrors` (expect no output).
- `scripts/lint` parses every `.lua` with `luac -p`.

## Evidence
- `home/private_dot_config/hypr/hyprland.lua`, `home/private_dot_config/hypr/modules/`
- `home/private_dot_config/hypr/hyprlock.conf` line "Format: hyprlang (the Lua API is Hyprland-only)"
- `/usr/share/hypr/stubs/hl.meta.lua` (installed by the hyprland package)
