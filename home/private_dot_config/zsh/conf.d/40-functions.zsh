# █▀▀ █░█ █▄░█ █▀▀ ▀█▀ █ █▀█ █▄░█ █▀
# █▀░ █▄█ █░▀█ █▄▄ ░█░ █ █▄█ █░▀█ ▄█
#
# Why: a one-shot question to the AI engine (`ai -p`, engine in ~/.config/ai/agent).
# Pipe context in:  journalctl -b -p err | ask "which of these matter?"
ask() { ai -p "$*"; }
