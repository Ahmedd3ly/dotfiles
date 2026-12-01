<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records why the Z16's dGPU is removed from the PCI bus on battery boots, and how not to hang the boot doing it.
-->
# 0009. gpu-off: the dGPU leaves the PCI bus on battery boots

- Status: accepted (power sessions, Nov 2026)
- Related: 0007, 0010

## Context
The RTX 4070 cannot runtime-suspend on this firmware (`Runtime D3 status: Not
supported`) and costs 7.5 to 8.3 W at idle, measured at the battery
(`nvidia-smi`'s 2.86 W understates it). The external G5 is the only screen on
the NVIDIA side, and it is not used on battery.

## Decision
`gpu-off.service` removes PCI functions 01:00.1 and 01:00.0 when the machine
boots on battery (`ConditionACPower=false`), **before** udev coldplug
(`Before=systemd-udev-trigger.service`, `DefaultDependencies=no`), so nvidia
never binds. `env-hyprland` adds the NVIDIA card to `AQ_DRM_DEVICES` only if
`/dev/dri/nvidia-dgpu` exists.

## Consequences
- About 8.3 W saved on battery (docs/POWER.md).
- On a battery boot the G5 and CUDA are unavailable until a rescan
  (`echo 1 | sudo tee /sys/bus/pci/rescan`, then restart the session) or an AC boot.
- The first version ran at multi-user.target and hung the boot (removal raced
  nvidia-drm). If a boot hangs: plug in the charger, or add
  `systemd.mask=gpu-off.service` to the kernel line (docs/RUNBOOK.md, Recovery).
- PCI addresses are this machine's: the unit lives only in the z16 overlay.

## Evidence
- `system/hosts/z16/etc/systemd/system/gpu-off.service`, `system/hosts/z16/units`
- `home/private_dot_config/uwsm/env-hyprland.tmpl`
- Check (battery boot): `lspci -d 10de:` prints nothing
