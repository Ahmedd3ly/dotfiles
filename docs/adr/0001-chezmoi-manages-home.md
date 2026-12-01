<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records why chezmoi owns $HOME's config, so nobody swaps it for stow or a bare repo without weighing what it buys.
-->
# 0001. chezmoi manages the files in $HOME

- Status: accepted (as built, before the 2026-11-22 review)
- Related: 0002, 0010

## Context
The desktop is about 270 files under `~/.config` and `~/.local`. Some differ per
machine (monitors, GPU variables, laptop-only bar modules), some must be seeded
once and then left to a generator (matugen's colour files), and a few need a
command after they change (user units, gsettings).

## Decision
chezmoi, with its source in `~/.local/share/chezmoi` (this repo). Edit the
source, run `chezmoi diff`, then `chezmoi apply`; never edit the deployed copy.

What chezmoi gives that a symlink farm does not:
- templates (`*.tmpl`, 9 today) read the host profile, so one repo serves every machine;
- `create_` files (15) seed a generated file once and never overwrite it;
- `run_onchange_` scripts (3) re-run only when their content changes (user units, GTK settings, the Projects emblem);
- `chezmoi diff` shows every byte before it lands.

## Consequences
- A change is two steps (edit source, apply). The `dots` shell function refuses to commit while home and repo disagree.
- Deployed files are copies, so an app that rewrites its own config (Heroic, lazy.nvim) shows up as drift in `chezmoi diff`; those files are ignored or seeded with `create_`.
- chezmoi must exist before the dotfiles can: ARCH_INSTALL installs it by hand before `chezmoi init`; `packages/core.lst` lists it so the audit keeps it.

## Evidence
- `home/` (the source state), `home/.chezmoiignore`, `home/.chezmoi.toml.tmpl`
- `home/private_dot_config/zsh/conf.d/42-dots.zsh` (`dots`)
- Count: `git ls-files home | grep -c '\.tmpl$'` = 9; `grep -c '/create_'` = 15
