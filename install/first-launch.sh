#!/usr/bin/env bash
# █▀▀ █ █▀█ █▀ ▀█▀   █░░ ▄▀█ █░█ █▄░█ █▀▀ █░█
# █▀░ █ █▀▄ ▄█ ░█░   █▄▄ █▀█ █▄█ █░▀█ █▄▄ █▀█
#
# Why: stable GPU names for an Intel + NVIDIA hybrid laptop. Card and render
# node numbers swap between boots; a udev rule gives the two GPUs fixed names,
# which AQ_DRM_DEVICES (~/.config/uwsm/env-hyprland, from the dotfiles) and
# `record` (VA-API on the iGPU) rely on:
#   /dev/dri/intel-igpu, /dev/dri/nvidia-dgpu                (card nodes)
#   /dev/dri/intel-igpu-render, /dev/dri/nvidia-dgpu-render  (render nodes)
# Only the udev rule is written; the uwsm env files come from chezmoi.
# Usage: first-launch.sh     (run as your user; sudo once for the rule)
# Safe to re-run; an existing rule is kept once as *.bak.
set -euo pipefail

info() { printf '\n==> %s\n' "$*"; }
case "${1:-}" in
    "") ;;
    -h|--help) awk '/^# Why:/ {p=1} /^set -e/ {exit} p {sub(/^# ?/, ""); print}' "$0"; exit 0 ;;
    *) echo "Unknown option: $1 (try --help)" >&2; exit 2 ;;
esac

info "Detecting GPUs"
gpus=$(lspci -D | grep -Ei 'vga|3d controller|display controller' || true)
echo "$gpus"
intel=$(grep -i intel <<<"$gpus" | awk '{print $1}' | head -n1 || true)
nvidia=$(grep -i nvidia <<<"$gpus" | awk '{print $1}' | head -n1 || true)
if [ -z "$intel" ] || [ -z "$nvidia" ]; then
    echo "Could not find both an Intel and an NVIDIA GPU. Nothing changed." >&2
    exit 1
fi
echo "Intel: $intel | NVIDIA: $nvidia"

info "Writing udev rule (card + render links for both GPUs)"
rule=/etc/udev/rules.d/10-gpu-names.rules
if [ -f "$rule" ] && [ ! -f "$rule.bak" ]; then sudo cp "$rule" "$rule.bak"; fi
sudo tee "$rule" >/dev/null <<EOF
KERNEL=="card*", KERNELS=="$intel", SUBSYSTEM=="drm", SUBSYSTEMS=="pci", SYMLINK+="dri/intel-igpu"
KERNEL=="card*", KERNELS=="$nvidia", SUBSYSTEM=="drm", SUBSYSTEMS=="pci", SYMLINK+="dri/nvidia-dgpu"
KERNEL=="renderD*", KERNELS=="$intel", SUBSYSTEM=="drm", SUBSYSTEMS=="pci", SYMLINK+="dri/intel-igpu-render"
KERNEL=="renderD*", KERNELS=="$nvidia", SUBSYSTEM=="drm", SUBSYSTEMS=="pci", SYMLINK+="dri/nvidia-dgpu-render"
EOF
sudo udevadm control --reload
sudo udevadm trigger --subsystem-match=drm --action=add
sudo udevadm settle

info "External outputs that need HDR forced off (monitor template in home/.chezmoitemplates/hypr/, by desc:, not connector)"
for s in /sys/class/drm/card*-*/status; do
    [ -r "$s" ] || continue
    [ "$(cat "$s")" = connected ] || continue
    n=${s#/sys/class/drm/card*-}
    n=${n%/status}
    case "$n" in eDP*) continue ;; esac
    echo "$n: supports_hdr = -1, supports_wide_color = -1"
done

info "Checks"
ls -l /dev/dri/
for name in intel-igpu nvidia-dgpu intel-igpu-render nvidia-dgpu-render; do
    if [ -e "/dev/dri/$name" ]; then
        echo "OK: /dev/dri/$name -> $(readlink -f "/dev/dri/$name")"
    else
        echo "MISSING: /dev/dri/$name (card links: Hyprland will not start; render: record falls back to x264)"
    fi
done
if [ -r /sys/module/nvidia_drm/parameters/modeset ]; then
    echo "nvidia_drm modeset: $(cat /sys/module/nvidia_drm/parameters/modeset) (want Y)"
else
    echo "nvidia_drm is not loaded (expected if the NVIDIA packages are not installed yet, or you have not rebooted)"
fi
grep -o 'nvidia_drm[^ ]*' /proc/cmdline || echo "No nvidia_drm options on the kernel command line"
command -v prime-run >/dev/null || echo "prime-run is missing: install nvidia-prime"

info "Done. On a first install, apply the dotfiles next; otherwise nothing else to do (the links are live)."
