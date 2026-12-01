<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records the repo's licence and the two exceptions to it.
-->
# 0014. GPL-3.0-or-later for the whole repo, with two exceptions

- Status: accepted 2026-11-29 (DECISIONS "Licence"); done in 4a54d0d (review R15)
- Related: 0017

## Context
The rofi layouts, two rasi menus, the animation presets and a few other files
are ported from HyDE, which is GPL-3.0. The repo had no licence at all.

## Decision
- The repo is GPL-3.0-or-later (`LICENSE`, the full text).
- `NOTICE` lists every HyDE-derived file by group; each names its source in its first lines.
- The socratic-tutor skill keeps its own MIT licence (Jane Street; `LICENSE.md` in its folder).
- KhatibScript.ttf (Ahmed's font) is GPL with the font exception, so documents that embed it are not covered by the GPL.

## Consequences
- Anyone may reuse any file under the GPL's terms; derived work stays GPL.
- Third-party material that is fetched rather than committed (Catppuccin GRUB and Spicetify themes, Midnight for Discord, HyDE's theme wallpapers) is not covered by this licence and is not redistributed here.

## Evidence
- `LICENSE`, `NOTICE`, `home/private_dot_config/agents/skills/socratic-tutor/LICENSE.md`
