<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records why there is no display manager and hyprlock is the login screen, with the security trade-offs stated once.
-->
# 0004. No display manager: tty1 autologin, hyprlock as the login screen

- Status: accepted (as built); trade-offs restated 2026-12-01 (review D49)
- Related: 0005, 0013

## Context
A display manager (SDDM, greetd) is one more package, daemon and theme to keep
in step with the desktop. The machine has one user.

## Decision
getty logs the user in on tty1 with no prompt (the autologin drop-in), zsh's
`.zprofile` starts Hyprland through uwsm, and Hyprland's first action is
`hyprlock`. The lock screen is the login screen.

## Consequences
Accepted trade-offs (single owner, physical access already means file access):
- **The session exists before the lock draws.** For the instant between
  Hyprland starting and hyprlock drawing, the desktop is unlocked; if hyprlock
  failed to start, it would stay open. Other ttys still ask for a password.
- **No disk encryption** (install/ARCH_INSTALL.md, Decisions). Anyone with the
  laptop can read the disk; autologin adds little to that.
- **Vesktop loads its theme from the network**: QuickCSS imports Midnight from
  raw.githubusercontent.com on every start. A compromised upstream could
  restyle (not script) the Discord client.
- If hyprlock crashes, recovery is from another tty (docs/RUNBOOK.md, Recovery).

## Evidence
- `system/common/etc/systemd/system/getty@tty1.service.d/autologin.conf`
- `home/private_dot_config/zsh/dot_zprofile`
- `home/private_dot_config/hypr/modules/autostart.lua` (first `hl.exec_cmd`: hyprlock)
- `home/private_dot_config/matugen/templates/vesktop-quickcss.css` (`@import`)
