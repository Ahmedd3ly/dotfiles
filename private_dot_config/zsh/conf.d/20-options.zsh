HISTFILE="$HOME/.local/state/zsh/history"
# zsh never creates the history file's directory; without it history is not saved.
[[ -d ${HISTFILE:h} ]] || mkdir -p -- ${HISTFILE:h}
HISTSIZE=10000
SAVEHIST=10000
setopt hist_ignore_dups share_history
setopt interactive_comments
autoload -Uz compinit && compinit
