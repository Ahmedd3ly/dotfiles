<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records which themes exist, what a theme changes, and what deliberately stays Mocha.
-->
# 0015. Three dark themes; the bar and lock screen stay Mocha

- Status: accepted 2026-11-29 (DECISIONS Q2, review R18); details 2026-11-30 (PLAN O4, O7); done in f879eca
- Related: 0006, 0016, 0017

## Context
The review found a theme switcher with one theme: either earn the plumbing
with a second theme or collapse it.

## Decision
Three dark themes, each a `palette.json` with the same keys (Catppuccin's role
names are the shared vocabulary):
- `catppuccin-mocha`
- `tokyo-night` (HyDE's Tokyo Night; missing roles from tokyonight.nvim)
- `nordic-blue` (HyDE's Nordic Blue)

A theme sets the neutrals for kitty, GTK, rofi, mako, Hyprland, starship and
hyprtoolkit; matugen still takes the accents from the wallpaper. The bar
(waybar) and the lock screen (hyprlock) stay Catppuccin Mocha in every theme
(O4): they sit on the wallpaper and were designed for Mocha. Neovim picks a
tokyonight style per theme (`nvim_style`: Mocha `moon`, Tokyo Night `night`, Nordic Blue `storm`, O7).

## Consequences
- `SUPER+Shift+T` (theme-pick → theme-set) switches theme; `SUPER+Shift+W` picks a wallpaper inside it.
- Each theme needs wallpapers in `~/Pictures/Wallpapers/<id>/` (ADR 0017).
- Adding a theme is one `palette.json` plus a wallpaper folder (docs/THEMING.md).

## Evidence
- `home/private_dot_config/themes/*/palette.json`
- `home/private_dot_config/waybar/theme.css`, `home/private_dot_config/hypr/hyprlock.conf` (Mocha literals)
- `home/dot_local/bin/executable_theme-set`, `home/dot_local/bin/executable_theme-pick`
