# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"
plugins=(git)
source $ZSH/oh-my-zsh.sh

. "$HOME/.cargo/env"
export PATH="$HOME/.local/bin:$PATH:$HOME/.spicetify"

# Hyprlain aliases
alias ..='cd ..'
alias ...='cd ../..'
alias md='mkdir'
alias lf='du -cksh *'
alias ll='ls -l'
alias la='ls -A'
alias l='ls -w1 -F'
alias cls='clear'
alias hl='cmatrix -bmsM"Rise and shine, Mister Freeman - rise and... shine."'

[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh
# Hyprlain: Lain eye as the prompt OS icon (after p10k config so it wins)
typeset -g POWERLEVEL9K_OS_ICON_CONTENT_EXPANSION=$'\uf06e'

alias claudet='TELEGRAM_BOT_TOKEN=$(<~/.claude/channels/telegram/token) claude --channels plugin:telegram@claude-plugins-official --append-system-prompt-file ~/.claude/channels/telegram/style.md'
