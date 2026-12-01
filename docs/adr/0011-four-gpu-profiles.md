<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records why there are exactly four GPU profiles and what each one changes.
-->
# 0011. Four GPU profiles: intel, amd, nvidia, hybrid-intel-nvidia

- Status: accepted 2026-11-29 (DECISIONS "GPU profiles"); LIBVA rule 2026-11-30 (PLAN O5)
- Related: 0010, 0012

## Context
GPU choice changes three things: packages (drivers, 32-bit drivers for games),
which cards Hyprland opens (`AQ_DRM_DEVICES`), and the VA-API driver.

## Decision
`gpu` is one of four values, asked at `chezmoi init`:

| gpu | packages | AQ_DRM_DEVICES | LIBVA_DRIVER_NAME |
|---|---|---|---|
| intel | `hw/intel.lst` | unset | iHD |
| amd | `hw/amd.lst` | unset | radeonsi |
| nvidia | `hw/nvidia.lst` | unset | unset (O5) |
| hybrid-intel-nvidia | intel + nvidia + `hw/hybrid-intel-nvidia.lst` | Intel first, NVIDIA only if its node exists | iHD |

Gaming adds `hw/<gpu>.gaming.lst` (hybrid: both). Only the hybrid profile needs
stable card names, made by `install/first-launch.sh` (a udev rule).

## Consequences
- Single-GPU machines leave GPU selection to Hyprland.
- Only hybrid-intel-nvidia runs on real hardware here. The intel, amd and nvidia profiles are checked by rendering (`scripts/lint`, 5 profiles) and by `pacman -Si` for their packages, not on a machine.

## Evidence
- `home/private_dot_config/uwsm/env-hyprland.tmpl`, `home/private_dot_config/uwsm/env.tmpl` (LIBVA block)
- `packages/hw/*.lst`, `packages/lists`, `install/first-launch.sh`
- Check: `packages/lists --override-data '{"gpu":"amd","cpu":"amd","laptop":false}'`
