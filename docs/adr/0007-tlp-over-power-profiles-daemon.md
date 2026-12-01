<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records why TLP, not power-profiles-daemon, does the power tuning.
-->
# 0007. TLP, not power-profiles-daemon, tunes power

- Status: accepted (as built, during the power sessions, Nov 2026)
- Related: 0008, 0009

## Context
The Z16's i9-13980HX turbo and the RTX 4070 dominate battery drain
(docs/POWER.md). The firmware exposes no `platform_profile` (msi-ec does not
support it), which is the knob power-profiles-daemon's platform driver uses.

## Decision
TLP with one drop-in, `/etc/tlp.d/10-z16.conf`. Stock `/etc/tlp.conf` stays
untouched. What it sets that the daily power use depends on:
- `CPU_MAX_PERF_ON_BAL=60` and `CPU_HWP_DYN_BOOST_ON_BAL=0`: a ceiling on battery;
- `CPU_BOOST_ON_SAV=0`: no turbo in the stretch profile;
- `RUNTIME_PM_ENABLE="01:00.0 01:00.1"`: autosuspend for the dGPU, which TLP's driver denylist would otherwise skip.

## Consequences
- The bar's profile switcher needs the power-profiles-daemon D-Bus API: tlp-pd provides it on top of TLP (ADR 0008).
- TLP asks for the systemd-rfkill units to be masked (`system/hosts/z16/units`).
- Not verified here: that power-profiles-daemon cannot set a CPU performance cap. The decision rests on TLP doing all of the above in one file.

## Evidence
- `system/hosts/z16/etc/tlp.d/10-z16.conf`, `system/hosts/z16/units`
- `packages/hw/laptop.lst` (tlp, tlp-pd)
- Check: `sudo tlp-stat -c` shows the drop-in's values
