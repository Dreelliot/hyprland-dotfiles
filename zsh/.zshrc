alias hx="helix"
alias cls="clear"
alias ls='ls --color'
alias la='ls --color -a'
alias ll='ls --color -la'
alias ..='cd ..'

source /usr/share/zinit/zinit.zsh
zinit light zsh-users/zsh-autosuggestions
zinit light zsh-users/zsh-completions

zinit snippet OMZP::git
zinit snippet OMZL::key-bindings.zsh
bindkey '^[[1;3D' backward-word
bindkey '^[[1;3C' forward-word
zinit light zsh-users/zsh-syntax-highlighting   # last: it wraps the keys defined above

autoload -U compinit && compinit -d ~/.cache/zsh/zcompdump

zinit cdreplay -q


HISTSIZE=5000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_save_no_dups
setopt hist_ignore_all_dups   # also skip duplicates while browsing with Up

zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

eval "$(zoxide init zsh)"

eval "$(oh-my-posh init zsh --config ~/.config/oh-my-posh/themes/onedark.omp.json)"
export PATH="$HOME/.local/bin:$PATH"
