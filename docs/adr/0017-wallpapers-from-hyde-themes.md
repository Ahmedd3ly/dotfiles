<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records where a new machine's wallpapers come from, and why they are fetched instead of shipped.
-->
# 0017. Wallpapers are fetched from HyDE's hyde-themes, not shipped

- Status: accepted 2026-12-02 (replaces the release-archive plan of DECISIONS "Wallpapers" and PLAN O10)
- Related: 0014, 0015

## Context
Every theme needs images in `~/Pictures/Wallpapers/<id>/`, or `theme-set`
fails with "no wallpapers" and a new machine shows a black screen. They were in
no repo (review D6). The images on the Z16 are HyDE's: of the 29 in the three
theme folders, 28 match files in HyDE's `hyde-themes` repository byte for byte
(sha256, checked 2026-12-02); the extra one is `sakura.png`. hyde-themes has no
licence file, and the art is by others (Kurzgesagt, Firewatch, Apex Legends,
Rain World). This repo is public and GPL.

## Decision
- install/ARCH_INSTALL.md (Phase 7) clones each theme's branch of
  `hyde-themes` (`Catppuccin-Mocha`, `Tokyo-Night`, `Nordic-Blue`) and copies its
  wallpaper folder into `~/Pictures/Wallpapers/<id>/`.
- Nothing is pinned or checksummed: the goal is a desktop with wallpapers on
  first login, not the same set as the Z16. Whatever the branches hold that day will do.
- The repo and its releases hold no images, so it redistributes none.
- Images added by hand (like `sakura.png`) stay local files.

## Consequences
- A new machine needs network access for the wallpapers (Phase 7).
- If HyDE renames or removes a branch, the fetch fails; any image dropped into
  the folder works instead.
- File names may differ from the Z16's (HyDE's `1 rain_world.png` is
  `rain_world_1.png` here). No script or config depends on a wallpaper's name.

## Evidence
- install/ARCH_INSTALL.md, Phase 7 (the fetch)
- NOTICE, "Not in this repository"
- Check after the fetch: `ls ~/Pictures/Wallpapers/*/ | head` lists images in each theme folder
