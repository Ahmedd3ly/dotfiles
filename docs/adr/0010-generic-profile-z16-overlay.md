<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records why the repo is machine-generic with the Z16 as an opt-in overlay, not a Z16-only setup.
-->
# 0010. Machine-generic repo; the Z16 is an opt-in overlay named `z16`

- Status: accepted 2026-11-29 (TRIAGE §4.4, overrides the DECISIONS "Multi-machine" ticks); name `z16` 2026-11-30 (PROGRESS, replaces PLAN O2)
- Related: 0011, 0012, 0013

## Context
The goal (BRIEF §1) is the same desktop on any x86_64 machine. Some files are
the Z16's alone: the G5 and eDP-1 monitor modes, gpu-off, the TLP drop-in,
spd5118, two udev rules and the rfkill masks.

## Decision
`chezmoi init` asks once per machine for `hardware`: `generic` (the default)
or `z16`. Everything else is host-agnostic. The overlay name is `z16`
everywhere: the chezmoi data value, `system/hosts/z16/`, the Hyprland monitors
fragment `monitors-z16.lua`, and `docs/hosts/z16.md`.
`hardware = z16` is refused unless `gpu = hybrid-intel-nvidia` and `laptop = true`.

## Consequences
- A new machine starts with `monitors-generic.lua` (preferred mode, auto position and scale) and only `system/common`.
- A second real machine would get its own overlay name, monitors fragment and `system/hosts/<name>/`; nothing else changes.
- Hyprland's monitors module is rendered from the fragment at apply time, so nothing is chosen at runtime and the Z16's deployed file stayed byte-identical (Phase 5: `chezmoi diff` empty).

## Evidence
- `home/.chezmoi.toml.tmpl` (`promptChoiceOnce . "hardware"` and the `fail` check)
- `home/.chezmoitemplates/hypr/monitors-generic.lua`, `home/.chezmoitemplates/hypr/monitors-z16.lua`, `home/private_dot_config/hypr/modules/monitors.lua.tmpl`
- `system/hosts/z16/`; `system/apply` reads `.hardware` when `--host` is not given
- Check: `chezmoi execute-template '{{ .hardware }}'`
