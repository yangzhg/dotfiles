# Portable Bash configuration.

if [[ $- != *i* ]]; then
  return 0 2>/dev/null || exit 0
fi

if [[ -r "$HOME/.shell_common" ]]; then
  # shellcheck disable=SC1091
  source "$HOME/.shell_common"
fi

alias reload="source ~/.bashrc"
alias bashrc="$EDITOR ~/.bashrc"

HISTSIZE=50000
HISTFILESIZE=100000
HISTCONTROL=ignoreboth:erasedups
shopt -s histappend
shopt -s checkwinsize
shopt -s globstar 2>/dev/null || true

if command -v fzf >/dev/null 2>&1 && [[ -t 0 && -t 1 ]]; then
  _dotfiles_fzf_init="$(fzf --bash 2>/dev/null)" && eval "$_dotfiles_fzf_init"
  unset _dotfiles_fzf_init
fi

if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init bash)"
fi

__dotfiles_git_branch() {
  local branch
  branch=$(git branch --show-current 2>/dev/null) || return
  [[ -n "$branch" ]] && printf ' (%s)' "$branch"
}

PS1='\u@\h:\w$(__dotfiles_git_branch)\$ '

if [[ -r "$HOME/.bashrc.local.migrated" ]]; then
  # shellcheck disable=SC1091
  source "$HOME/.bashrc.local.migrated"
fi

if [[ -r "$HOME/.bashrc.local" ]]; then
  # shellcheck disable=SC1091
  source "$HOME/.bashrc.local"
fi
