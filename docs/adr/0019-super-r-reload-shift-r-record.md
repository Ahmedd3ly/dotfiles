<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records which key reloads Hyprland and which one records the screen.
-->
# 0019. SUPER+R reloads Hyprland, SUPER+Shift+R records

- Status: accepted 2026-11-30 (PLAN O9; review D52); done in 3672eb6
- Related: 0018

## Context
Commit c92b9f7 moved `record` to SUPER+R and dropped the SUPER+Shift+R
`hyprctl reload` bind, likely by accident; comments still named SUPER+Alt+R (D51).

## Decision
SUPER+R runs `hyprctl reload` (frequent while editing the config);
SUPER+Shift+R starts and stops `record` (rarer, harder to hit by mistake).

## Consequences
- `keyhint` (SUPER+`) shows both, since it reads `hyprctl binds` live.

## Evidence
- `home/private_dot_config/hypr/modules/binds.lua` (`M("R")`, `M("SHIFT + R")`)
- Check: `hyprctl binds -j | jq -r '.[] | select(.key=="R") | "\(.modmask) \(.description)"'` prints `64 [Session] reload config` and `65 [Screenshot] record focused monitor` (64 = SUPER, 65 = SUPER+Shift)
