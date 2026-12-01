-- ▄▀█ █░█ ▀█▀ █▀█ █▀ ▀█▀ ▄▀█ █▀█ ▀█▀
-- █▀█ █▄█ ░█░ █▄█ ▄█ ░█░ █▀█ █▀▄ ░█░
--
-- Why: only what has no systemd user unit starts here. Waybar, mako, hypridle
-- and the rest are user units (run_onchange_after_enable-user-units.sh),
-- started by uwsm with graphical-session.target (most restart on failure).

-- hyprlock is the login screen: tty1 logs in by itself (RUNBOOK). Not under
-- `uwsm app`, so it starts with no delay; without autologin it asks twice.

hl.on("hyprland.start", function()
    hl.exec_cmd("hyprlock --immediate-render --no-fade-in")     -- first: lock the fresh session
    hl.exec_cmd("uwsm app -- awww-daemon")                       -- wallpaper; restores the last image
    hl.exec_cmd("uwsm app -- wl-clip-persist --clipboard regular") -- keep copies after the source app closes
    hl.exec_cmd("uwsm app -- playerctld daemon")                 -- one "current player" for the bar and media keys
end)
