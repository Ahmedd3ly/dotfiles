# █▄▀ █▀▀ █▄█ █▀
# █░█ ██▄ ░█░ ▄█
#
# Why: emacs-style line editing, and the keys zsh leaves unbound. zsh picks vi
# mode itself when $EDITOR contains "vi" (nvim), and there Delete (ESC [ 3 ~)
# read as Esc then "~" (toggle case): it capitalised the line.
bindkey -e

# Sequences come from terminfo where it knows them (kitty sets TERM=xterm-kitty).
bindkey "${terminfo[kdch1]:-^[[3~}" delete-char          # Delete
bindkey "${terminfo[khome]:-^[[H}"  beginning-of-line    # Home
bindkey "${terminfo[kend]:-^[[F}"   end-of-line          # End
bindkey '^[[1;5C' forward-word                           # Ctrl+Right
bindkey '^[[1;5D' backward-word                          # Ctrl+Left
bindkey '^[[3;5~' kill-word                              # Ctrl+Delete
bindkey '^H'      backward-kill-word                     # Ctrl+Backspace
