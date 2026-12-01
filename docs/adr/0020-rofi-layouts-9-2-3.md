<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records which rofi layouts were kept and why the switcher went.
-->
# 0020. Three rofi layouts: 9 (launcher), 2 (windows), 3 (files)

- Status: accepted 2026-11-29 (DECISIONS R17), amended 2026-11-30 (PLAN O1: 3, not 11); done in abac5cf
- Related: 0014

## Context
Twelve HyDE rofi layouts (about 1,900 lines), twelve preview images and the
`rofi-style` switcher were kept for a choice that had settled.

## Decision
Keep `style_9.rasi` (app launcher), `style_2.rasi` (window switcher) and
`style_3.rasi` (file browser); delete the other nine, the previews and `rofi-style`.

## Consequences
- 22 files fewer; the layouts in use are fixed by `rofi-launch`, not a picker.
- The three kept files are HyDE ports, so they stay listed in `NOTICE`.

## Evidence
- `home/private_dot_config/rofi/styles/` (three files)
- `home/dot_local/bin/executable_rofi-launch`
