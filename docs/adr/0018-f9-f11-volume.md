<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records why F9, F10 and F11 stay volume keys.
-->
# 0018. F9, F10, F11 stay volume keys

- Status: accepted 2026-11-29 (DECISIONS Q3; review B11 and R19 wont-fix)
- Related: 0019

## Context
The review noted that binding plain F9 to F11 globally hides them from apps:
Firefox's F11 fullscreen, debugger step keys (nvim-dap F10/F11).

## Decision
Keep them: F9 mutes, F10 lowers, F11 raises the volume, matching the printed
keys on this keyboard. Pressing Fn with them does the same today. No debugger
workflow needs them now.

## Consequences
- Apps never see F9 to F11. Firefox fullscreen is still on its menu.
- What Fn+F9 to F11 actually send is unknown: `wev` did not capture the presses.

## Evidence
- `home/private_dot_config/hypr/modules/binds.lua` (the `F9`, `F10`, `F11` binds)
- Check: `hyprctl binds -j | jq -r '.[] | select(.key|test("^F(9|10|11)$")) | .key + " " + .description'`
