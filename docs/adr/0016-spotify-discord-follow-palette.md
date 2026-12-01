<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records how Spotify and Discord follow the desktop theme, and why it isn't the 'import a ready theme' rule first chosen.
-->
# 0016. Spotify and Discord take the theme's palette

- Status: accepted 2026-12-01 (Ahmed, Phase 7 R18b; supersedes PLAN O6); done in 71c86e2 to 0d308de
- Related: 0015

## Context
PLAN O6 said: follow Tokyo Night and Nord only with a ready-made theme, no
custom CSS, else stay Mocha. The ready themes found were full layouts (Sleek,
Comfy) or unmaintained, and did not match kitty's colours.

## Decision
Match kitty's palette in every theme:
- **Spotify**: Spicetify theme `anubis` = Catppuccin's layout (`user.css`, `theme.js`, linked) + a `color.ini` matugen renders from the palette. `wall-set` runs `spicetify refresh` and `spotify-reload`, which swaps the colour stylesheet over Spotify's local DevTools port, so a running Spotify recolours without a restart.
- **Discord** (Vesktop): Midnight (refact0r/midnight-discord, MIT) for every theme, imported in QuickCSS and recoloured through its CSS variables, which matugen fills.

## Consequences
- Custom CSS after all, but only colour variables; the layouts stay upstream's.
- Spotify's DevTools port (9222, localhost) lets any local process drive Spotify: accepted on a single-user machine.
- Both are client mods the services' terms forbid; cosmetic mods are rarely acted on.
- One-time setup is manual: docs/RUNBOOK.md, Apps.

## Evidence
- `home/private_dot_config/matugen/templates/spicetify-color.ini`, `home/private_dot_config/matugen/templates/vesktop-quickcss.css`
- `home/private_dot_config/private_spicetify/private_Themes/anubis/`, `home/dot_local/bin/executable_spotify-reload`, `home/private_dot_config/spotify-launcher.conf`
- `home/dot_local/bin/executable_wall-set` (step 2a)
