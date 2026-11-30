# Packages

Why: every package installed on purpose, one line each with its reason, split
by what a machine is (the host profile from `chezmoi init`). A rebuild installs
exactly these; `spring-clean` checks the live system against them.

## Which lists a profile gets

`packages/lists` turns the profile (chezmoi data) into list files. Always:
`base.lst core.lst desktop.lst hw/cpu-<cpu>.lst`, then:

| data | adds |
|---|---|
| `gpu = intel` / `amd` / `nvidia` | `hw/<gpu>.lst` |
| `gpu = hybrid-intel-nvidia` | `hw/intel.lst hw/nvidia.lst hw/hybrid-intel-nvidia.lst` |
| `laptop = true` | `hw/laptop.lst` |
| `dev = true` | `dev.lst` |
| `work_odoo = true` | `work_odoo.lst` |
| `gaming = true` | `gaming.lst` + `hw/<gpu>.gaming.lst` (hybrid: intel + nvidia) |

`base.lst` + `hw/cpu-<cpu>.lst` are the pacstrap set (install/ARCH_INSTALL.md,
Phase 3). They are in the output too: `--needed` skips them, and the audit
covers them.

## Install

```sh
~/.local/share/chezmoi/packages/lists | xargs cat | awk '!/^[[:space:]]*#/ && NF {print $1}' | paru -S --needed -
```

Preview another profile without changing your config:
`packages/lists --override-data '{"gpu":"amd","cpu":"amd","laptop":false}'`.
Gaming needs `[multilib]` (system/common pacman.conf) before this runs.

## Audit

`spring-clean`, section 7, compares the lists with `pacman -Qqe` both ways. By hand:

```sh
L=~/.local/share/chezmoi/packages
comm -3 <($L/lists | xargs awk '!/^[[:space:]]*#/ && NF {print $1}' | sort -u) <(pacman -Qqe | sort)
```

Left column: listed, not installed explicitly. Right column: installed, not listed.
On a machine installed from these lists both are empty.

## Not listed on purpose

Hard dependencies of a listed package on every profile that would list them,
so pacman installs them anyway:

| package | pulled in by |
|---|---|
| `sudo` | base-devel |
| `lua`, `mesa`, `xorg-xwayland` | hyprland (D16) |
| `dconf` | gvfs, file-roller, pipewire-pulse |
| `vulkan-icd-loader` | vulkan-intel, vulkan-radeon |
| `nvidia-utils` | nvidia-open, nvidia-prime |
| `egl-wayland` | nvidia-utils |

`qt6ct` was dropped with `QT_QPA_PLATFORMTHEME` (DECISIONS, D19).

A machine installed before this split has them marked explicit. Once:
`sudo pacman -D --asdeps sudo lua mesa xorg-xwayland dconf vulkan-icd-loader nvidia-utils egl-wayland`
(only the installed ones), and `sudo pacman -Rns qt6ct`.

## Adding a package

- One line: `name  # reason`, in the list for the profile key that needs it.
- Official repos over the AUR. An AUR line starts its reason with `(AUR)` and
  says why no official package fits.
- Not a hard dependency of something already listed (`pacman -Qi <pkg>`, Required By).
