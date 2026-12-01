<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records why a wallpaper change still reloads all of Hyprland, after testing the alternative.
-->
# 0027. `wall-set` keeps the full `hyprctl reload`

- Status: accepted 2026-11-30 (review D41, tested in Phase 7)
- Related: 0003, 0006

## Context
`wall-set` recolours window borders with `hyprctl reload`, which re-applies
monitors, binds and rules on every wallpaper pick. The review asked whether
only the border colours could be set.

## Decision
Keep the full reload. Tested: `hyprctl eval` can set the border colours (red,
then restored), but:
- re-running `look.lua` alone undoes game mode's overrides;
- the tutor window rule can't be replaced through the API (enable/disable only);
- the full reload takes about 13 ms, with all state in files (accents, palette,
  animation choice, game mode), so nothing is lost.

## Consequences
- Every wallpaper pick re-applies the monitor settings. If an output is stuck after a reload, unplug and replug it (`home/.chezmoitemplates/hypr/monitors-z16.lua`, header).

## Evidence
- `home/dot_local/bin/executable_wall-set` (step 2c)
- `home/private_dot_config/hypr/modules/gamemode.lua`
