#!/bin/sh
# █▀▀ ▀█▀ █▄▀
# █▄█ ░█░ █░█
#
# Why: GTK on Wayland reads icons and cursor from gsettings (dconf state, not a file
# chezmoi tracks), so this sets them; keep in step with gtk-{3,4}.0/settings.ini and
# XCURSOR_THEME in uwsm/env. Light/dark is theme-set's, so apply never flips it back.
set -eu

command -v gsettings >/dev/null || exit 0
g="gsettings set org.gnome.desktop.interface"

$g icon-theme    'Tela-circle-dracula'
$g cursor-theme  'Bibata-Modern-Ice'
$g cursor-size   24
