<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records why /etc files live in system/ and are installed by a reviewing script, never automatically.
-->
# 0013. The /etc layer lives in `system/`, installed by `system/apply`

- Status: accepted 2026-11-30 (review R1; Phase 4); `@USER@` placeholder (PLAN O3)
- Related: 0002, 0010

## Context
What makes the machine boot, sleep its GPU and last on battery lived only in
etckeeper, which is local and can hold secrets (review: "half the system is not
in the repo"). chezmoi manages `$HOME` only.

## Decision
- Non-secret `/etc` files sit at their real paths under `system/common/etc/` (every machine) and `system/hosts/<name>/etc/` (one machine).
- `system/apply` shows `diff -u live repo` per file; with `--install` it asks y/N per file and uses `sudo install -D`. It keeps the first original as `<file>.anubis-bak`, never runs follow-up commands (it prints them), and never changes unit states (it checks `units` files and prints the `systemctl` line).
- Stock files stay stock: GRUB, journald and mkinitcpio are changed only through drop-ins.
- Repo-only documentation lines start with `#:` and are stripped before compare and install, so live files stay byte-identical to what was tracked.
- `@USER@` (the autologin user) is replaced with `$USER` before compare.

## Consequences
- A rebuild gets the power and boot setup from the repo, one reviewed file at a time.
- Secrets (NetworkManager connections, sudoers, shadow) and generated files stay local: `system/README.md` lists each with the reason.
- etckeeper still records every live change.

## Evidence
- `system/apply`, `system/README.md`, `system/common/units`, `system/hosts/z16/units`
- Check: `system/apply` (dry run) ends with `N identical, 0 differ` and exits 0 on a machine that is up to date
