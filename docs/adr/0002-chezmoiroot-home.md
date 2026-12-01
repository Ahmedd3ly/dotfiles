<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records why the chezmoi source lives in home/ behind .chezmoiroot, so the repo root can hold docs, packages and system files.
-->
# 0002. `.chezmoiroot` points chezmoi at `home/`

- Status: accepted 2026-11-30 (DECISIONS "Layout"; done in 8e3996e)
- Related: 0001, 0013

## Context
Before the restructure the source state was the repo root, so every non-home
file (README, install notes, package list) needed a `.chezmoiignore` line, and
there was no clean place for `/etc` files or docs.

## Decision
A one-line `.chezmoiroot` (`home`). chezmoi reads the source state from `home/`;
the root holds `docs/`, `install/`, `packages/`, `system/`, `scripts/`.

## Consequences
- `chezmoi source-path` is `…/chezmoi/home`; `chezmoi cd` still opens the repo
  root (the working tree). Scripts that need the repo use the working tree
  (`ai-term`, `spring-clean`: d5e959e).
- `~/.config` stays `private_dot_config` (0700): renaming it would loosen permissions (PLAN T1).
- The move was `git mv` only; `chezmoi diff` was empty afterwards (PROGRESS Phase 3).

## Evidence
- `.chezmoiroot`; commits 8e3996e, 822881e, cfd9871, d5e959e
- Check: `chezmoi source-path` ends in `/home`; `chezmoi diff` is empty
