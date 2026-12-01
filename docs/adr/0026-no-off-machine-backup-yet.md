<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records that off-machine backup is a known gap, accepted for now.
-->
# 0026. Off-machine backup: not now

- Status: accepted 2026-11-30 (PLAN O11; review D45)

## Context
Timeshift snapshots and etckeeper live on the same disk as the system. The
dotfiles are on GitHub; personal files and `/etc`'s history are not anywhere else.

## Decision
No off-machine backup tool is added in this restructure. This record exists so
the gap is a known, dated choice and not an oversight.

## Consequences
- A dead disk loses home data outside the repo, the etckeeper history and the
  Secure Boot keys unless they were copied by hand (docs/SECURE-BOOT.md asks for an offline copy of `/var/lib/sbctl`).
- The repo rebuilds the system itself: packages, dotfiles and `/etc` (`system/`).

## Evidence
- README.md (Honest notes: snapshots on the same disk)
