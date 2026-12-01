<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records why tlp-pd stays installed: it feeds the bar's profile switcher.
-->
# 0008. tlp-pd stays, for the bar's profile switcher

- Status: accepted 2026-11-29 (DECISIONS "tlp-pd"); done in 6144381
- Related: 0007

## Context
The review found tlp-pd justified by a bar module that was commented out
(review D15). Either the module comes back or the package goes.

## Decision
Re-enable waybar's `power-profiles-daemon` module. tlp-pd implements the
power-profiles-daemon D-Bus API and maps it onto TLP's profiles, so a click on
the bar switches TLP between performance, balanced and power-saver.

## Consequences
- Laptops get `tlp` and `tlp-pd` from `packages/hw/laptop.lst`; both services are enabled by hand once (the list's last comment).
- Machines with `laptop = false` get neither the packages nor the module (`waybar/config.jsonc.tmpl`).

## Evidence
- `home/private_dot_config/waybar/config.jsonc.tmpl` (`"power-profiles-daemon"`)
- `packages/hw/laptop.lst`
- Check: `tlpctl get` prints the active profile (`performance` on AC)
