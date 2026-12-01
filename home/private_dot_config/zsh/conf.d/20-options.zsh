# █▀█ █▀█ ▀█▀ █ █▀█ █▄░█ █▀
# █▄█ █▀▀ ░█░ █ █▄█ █░▀█ ▄█
#
# Why: history in XDG state, shared between shells; completion cache in XDG cache.
HISTFILE="$HOME/.local/state/zsh/history"
# zsh never creates the history file's directory; without it history is not saved.
[[ -d ${HISTFILE:h} ]] || mkdir -p -- ${HISTFILE:h}
HISTSIZE=10000
SAVEHIST=10000
setopt hist_ignore_dups share_history
setopt interactive_comments
# Completion cache in XDG cache, not ~/.config/zsh/.zcompdump (R5).
[[ -d ${XDG_CACHE_HOME:-$HOME/.cache}/zsh ]] || mkdir -p -- ${XDG_CACHE_HOME:-$HOME/.cache}/zsh
autoload -Uz compinit && compinit -d "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"
