if [[ -r "$HOME/.bashrc" ]]; then
  # shellcheck disable=SC1091
  source "$HOME/.bashrc"
fi

if [[ -r "$HOME/.bash_profile.local.migrated" ]]; then
  # shellcheck disable=SC1091
  source "$HOME/.bash_profile.local.migrated"
fi

if [[ -r "$HOME/.bash_profile.local" ]]; then
  # shellcheck disable=SC1091
  source "$HOME/.bash_profile.local"
fi
