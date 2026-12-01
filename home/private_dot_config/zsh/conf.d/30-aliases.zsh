# ▄▀█ █░░ █ ▄▀█ █▀
# █▀█ █▄▄ █ █▀█ ▄█
#
# Why: short names for tools used daily. Core commands aren't shadowed (no
# cat=bat), so muscle memory works on servers too; ls -> eza is the exception, a
# drop-in that only changes the look. Fuzzy finding: `fzf --zsh` (90-init).

alias ls='eza --icons=auto --group-directories-first'
alias ll='ls -lh --git'          # long, human sizes, git status column
alias la='ll -a'                 # + dotfiles
alias lt='ls --tree --level=2'   # tree, two levels; `lt --level=4` for deeper
alias ff='clear; fastfetch'      # showcase; config in ~/.config/fastfetch
alias sysup=sysupdate            # same panel as the bar: snapshot only when the batch needs one
