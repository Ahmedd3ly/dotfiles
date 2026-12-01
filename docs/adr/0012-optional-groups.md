<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records which parts of Anubis are optional per machine and what a new machine gets by default.
-->
# 0012. Optional groups: dev and gaming default on, Odoo work off

- Status: accepted 2026-11-29 (DECISIONS "Optional groups")
- Related: 0010, 0011, 0021

## Context
Not every machine needs the .NET/Python toolchain, Steam, or the Odoo work
setup. Each is a set of packages and some config files.

## Decision
Three booleans, asked once by `chezmoi init`, with these defaults on a new machine:

| key | default | packages | config it gates |
|---|---|---|---|
| `dev` | yes | `dev.lst` | `nvim/lua/plugins/lang-dotnet.lua` |
| `gaming` | yes | `gaming.lst` + `hw/<gpu>.gaming.lst` | none (needs `[multilib]`, in `system/common/etc/pacman.conf`) |
| `work_odoo` | no | `work_odoo.lst` | `~/.config/odoo`, `45-odoo.zsh`, `lang-odoo.lua` |

Two more keys are hardware facts with a detected default: `cpu` (from
`/proc/cpuinfo`) and `laptop` (a `BAT*` power supply exists). `laptop` adds
`hw/laptop.lst`, the bar's battery modules and `battery-notify`.

## Consequences
- Change an answer with `chezmoi init --prompt`; a plain `chezmoi init` reuses the stored answers.
- Files a group gates are skipped through the templated `home/.chezmoiignore`.

## Evidence
- `home/.chezmoi.toml.tmpl`, `home/.chezmoiignore`, `packages/README.md`
- Check: `chezmoi data | jq '{dev, gaming, work_odoo, laptop, cpu}'`
