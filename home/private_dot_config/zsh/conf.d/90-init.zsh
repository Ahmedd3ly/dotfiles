# █ █▄░█ █ ▀█▀
# █ █░▀█ █ ░█░
#
# Why: prompt, fzf keys (Ctrl-T files, Alt-C cd, Ctrl-R history), suggestions and
# highlighting. syntax-highlighting is sourced last, as its README requires.
eval "$(starship init zsh)"
source <(fzf --zsh)
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
