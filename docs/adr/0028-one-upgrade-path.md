<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records which command is the normal way to upgrade, and when a snapshot is taken.
-->
# 0028. One upgrade path: `sysupdate`

- Status: accepted 2026-11-30 (review R13, D11; done in 2263f24)

## Context
There were three ways to upgrade (`sysup`, the bar's `sysupdate`,
`spring-clean --upgrade`), with different snapshot rules, and no default.

## Decision
`sysupdate` (the bar's update icon; `sysup` is now an alias of it) is the
normal path. It lists what is pending and takes a Timeshift snapshot first only
when the batch holds a package matching its `CRITICAL` list: linux,
linux-firmware*, nvidia*, systemd, mesa, hyprland, aquamarine, hyprlang, hyprutils.
`spring-clean --upgrade` stays as the monthly housekeeping run (snapshot,
`paru -Syu`, pacdiff, then the clean-up and the package audit).

## Consequences
- Fewer pointless snapshots; the risky packages (kernel, drivers, the young Hyprland Lua stack) always get one.
- Snapshots taken this way are on-demand, so Timeshift never prunes them: clean up with `sudo timeshift --list` / `--delete`.

## Evidence
- `home/dot_local/bin/executable_sysupdate` (`CRITICAL=`), `home/private_dot_config/zsh/conf.d/30-aliases.zsh` (`sysup`)
- `home/dot_local/bin/executable_spring-clean` (`--upgrade`)
