<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records why qt6ct and QT_QPA_PLATFORMTHEME were dropped.
-->
# 0023. qt6ct dropped

- Status: accepted 2026-11-29 (DECISIONS "qt6ct"); done in b194536, corrected in 19de492

## Context
qt6ct was listed to style the screen-share picker. No Qt app is used.

## Decision
Remove `qt6ct` and `QT_QPA_PLATFORMTHEME` from `uwsm/env`.

## Consequences
- The share picker is unaffected: `hyprland-share-picker` is drawn with hyprtoolkit, not Qt (`ldd /usr/bin/hyprland-share-picker` lists libhyprtoolkit and no Qt; b194536's message said otherwise and 19de492 corrected it). Its colours come from `~/.config/hypr/hyprtoolkit.conf` (matugen).
- Known cosmetic issue, unrelated to this change: the picker's "Cancel" wraps to "Canc-el" at scale 1.67 (hyprtoolkit button width).

## Evidence
- `home/private_dot_config/uwsm/env.tmpl` (no `QT_QPA_PLATFORMTHEME`)
- `home/private_dot_config/matugen/templates/hyprtoolkit.conf`
- Check: `pacman -Q qt6ct` reports it is not installed
