<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records that the Odoo and .NET editor setup is part of the repo, and where Odoo lives.
-->
# 0021. The Odoo and .NET Neovim setup is in the repo; Odoo lives in `~/Projects/odoo`

- Status: accepted 2026-11-29 (DECISIONS Q4); done in 881e31a, e2a85c8
- Related: 0012, 0022

## Context
The review found the HyDE-era `odoo.lua` and `dotnet.lua` not ported, although
Odoo and .NET are the daily work.

## Decision
- `lang-odoo.lua` (odoo-ls, Odoo paths) and `lang-dotnet.lua` (easy-dotnet with its bundled netcoredbg) are tracked.
- The Odoo root is `~/Projects/odoo` (lower case), as `45-odoo.zsh` and `lang-odoo.lua` already assumed.
- Both are gated by the profile: `.NET` by `dev`, Odoo by `work_odoo` (ADR 0012).
- `~/.config/odoo/client.conf.template` is tracked with a placeholder master password (D60, 3be3214).

## Consequences
- A machine with `work_odoo = false` has no Odoo files at all.
- The Odoo workflow is described in `~/.config/odoo/README.md` (tracked).

## Evidence
- `home/private_dot_config/nvim/lua/plugins/lang-odoo.lua`, `home/private_dot_config/nvim/lua/plugins/lang-dotnet.lua`
- `home/private_dot_config/zsh/conf.d/45-odoo.zsh`, `home/private_dot_config/odoo/`
