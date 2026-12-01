<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records why Hyprland is started by uwsm from the tty1 login shell with exec, and what that costs.
-->
# 0005. uwsm starts Hyprland from the tty1 login shell (`exec`)

- Status: accepted (as built); kept by BRIEF §7
- Related: 0004

## Context
With no display manager something must start the session. uwsm wraps
Hyprland in systemd user units: it loads the environment files, activates
`graphical-session.target` (which starts waybar, mako, hypridle…) and tears
them down on logout.

## Decision
`~/.config/zsh/.zprofile` runs
`if uwsm check may-start; then exec uwsm start hyprland.desktop; fi`.
`may-start` says yes only on tty1, in a login shell, with no session running.
`exec` replaces the shell, so logging out of Hyprland ends the login: getty
autologs in again and the user lands on the lock screen, never on a shell.

## Consequences
- **Login loop if Hyprland cannot start** (review B7): the shell exits, getty
  logs in again, uwsm fails again. The escape is another tty: Ctrl+Alt+F2, log
  in, fix the cause (docs/RUNBOOK.md, Recovery). `exec` stays: a shell left
  behind on tty1 would be an unlocked prompt.
- Environment lives in `~/.config/uwsm/env` and `env-hyprland`, read before
  Hyprland starts, not in zsh: a variable set in zsh is invisible to the session.

## Evidence
- `home/private_dot_config/zsh/dot_zprofile`
- `home/private_dot_config/uwsm/env.tmpl`, `home/private_dot_config/uwsm/env-hyprland.tmpl`
- Check: `uwsm check may-start; echo $?` in a terminal inside the session prints a non-zero status
