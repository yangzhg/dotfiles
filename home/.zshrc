# Portable Zsh configuration.

# Prefer common package-manager prefixes when they exist.
for _dotfiles_prefix in /opt/homebrew /usr/local /home/linuxbrew/.linuxbrew; do
  [[ -d "$_dotfiles_prefix/bin" ]] && path=("$_dotfiles_prefix/bin" $path)
  [[ -d "$_dotfiles_prefix/sbin" ]] && path=("$_dotfiles_prefix/sbin" $path)
done
unset _dotfiles_prefix

export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
export DEFAULT_USER="${DEFAULT_USER:-$USER}"
ZSH_THEME="${ZSH_THEME:-robbyrussell}"

plugins=(git brew history node npm sudo web-search gh colored-man-pages extract copyfile copypath)
for _dotfiles_plugin in zsh-autosuggestions zsh-syntax-highlighting; do
  [[ -d "${ZSH_CUSTOM:-$ZSH/custom}/plugins/$_dotfiles_plugin" ]] && plugins+=("$_dotfiles_plugin")
done
unset _dotfiles_plugin

if [[ -d "${ZSH_CUSTOM:-$ZSH/custom}/plugins/zsh-completions/src" ]]; then
  fpath=("${ZSH_CUSTOM:-$ZSH/custom}/plugins/zsh-completions/src" $fpath)
fi

if [[ -r "$HOME/.zshrc.local.pre" ]]; then
  source "$HOME/.zshrc.local.pre"
fi

if [[ -r "$ZSH/oh-my-zsh.sh" ]]; then
  source "$ZSH/oh-my-zsh.sh"
else
  autoload -Uz compinit
  compinit
fi

if [[ -r "$HOME/.shell_common" ]]; then
  source "$HOME/.shell_common"
fi

alias reload="source ~/.zshrc"
alias zshrc="$EDITOR ~/.zshrc"

if [[ -r "$HOME/.iterm2_shell_integration.zsh" ]]; then
  source "$HOME/.iterm2_shell_integration.zsh"
fi

if command -v fzf >/dev/null 2>&1 && [[ -o interactive && -t 0 && -t 1 ]]; then
  _dotfiles_fzf_init="$(fzf --zsh 2>/dev/null)" && eval "$_dotfiles_fzf_init"
  unset _dotfiles_fzf_init
fi

if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi

# Drop inherited PATH entries that no longer exist and remove duplicates.
typeset -a _dotfiles_clean_path
for _dotfiles_path_entry in "${path[@]}"; do
  [[ -d "$_dotfiles_path_entry" ]] && _dotfiles_clean_path+=("$_dotfiles_path_entry")
done
path=("${_dotfiles_clean_path[@]}")
typeset -U path
unset _dotfiles_clean_path _dotfiles_path_entry

if [[ -r "$HOME/.zshrc.local.migrated" ]]; then
  source "$HOME/.zshrc.local.migrated"
fi

if [[ -r "$HOME/.zshrc.local" ]]; then
  source "$HOME/.zshrc.local"
fi
