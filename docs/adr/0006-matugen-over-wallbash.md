<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records why matugen, not HyDE's wallbash, turns the wallpaper into colours.
-->
# 0006. matugen, not wallbash, derives the colours

- Status: accepted (as built)
- Related: 0015, 0027

## Context
HyDE colours its desktop with wallbash: per-theme repos plus shell glue
(hyde-shell) and a daemon-like set of scripts. Anubis keeps HyDE's look but
wanted one small, legible path from a wallpaper to every app.

## Decision
matugen (one binary, in the official repos) renders 18 templates. One script,
`wall-set`, is the only caller:
`matugen image <img> -m <mode> --import-json <theme>/palette.json`.
Neutrals (base, text, surfaces) come from the theme's `palette.json`; accents
come from the wallpaper (`source_color_index = 0`, the dominant colour).
After matugen exits, `wall-set` signals the five programs that hold colours in
memory (kitty, waybar, mako, Hyprland, cava); everything else reads its file
when it next opens. No hooks per template (they fire per file and caught mako
half-written).

## Consequences
- No background colour daemon. Nothing runs at login: awww and matugen's
  outputs persist.
- Every colour file is generated: edit `~/.config/matugen/templates`, never the output.
- A fresh machine gets Mocha seeds from chezmoi (`create_` files) until the first `wall-set`.

## Evidence
- `home/private_dot_config/matugen/config.toml`, `home/private_dot_config/matugen/templates/` (18 files)
- `home/dot_local/bin/executable_wall-set` (steps 2 and 2c)
- docs/THEMING.md (the whole pipeline)
