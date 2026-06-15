#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=0
WITH_DEPS=0
WITH_LANGS=0
WITH_OMZ=0
TIMESTAMP="$(date +%Y%m%d%H%M%S)"

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Options:
  --dry-run     Print actions without changing files.
  --with-deps   Install OS packages, vim-plug, and Vim plugins.
  --with-langs  Install language runtimes and formatters for Vim LSP/fixers.
  --with-omz    Install Oh My Zsh and optional Zsh plugins.
  -h, --help    Show this help.
EOF
}

log() {
  printf '%s\n' "$*"
}

warn() {
  printf 'warning: %s\n' "$*" >&2
}

run() {
  if (( DRY_RUN )); then
    printf 'dry-run:'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

sudo_run() {
  if (( EUID == 0 )); then
    run "$@"
  elif command -v sudo >/dev/null 2>&1; then
    run sudo "$@"
  else
    warn "sudo is required to run: $*"
    return 1
  fi
}

try_sudo_run() {
  if ! sudo_run "$@"; then
    warn "optional dependency command failed: $*"
  fi
}

try_run() {
  if ! run "$@"; then
    warn "optional command failed: $*"
  fi
}

while (($#)); do
  case "$1" in
    --dry-run)
      DRY_RUN=1
      ;;
    --with-deps)
      WITH_DEPS=1
      ;;
    --with-langs)
      WITH_LANGS=1
      ;;
    --with-omz)
      WITH_OMZ=1
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      warn "unknown option: $1"
      usage
      exit 2
      ;;
  esac
  shift
done

backup_path() {
  local target="$1"
  local backup="${target}.backup.${TIMESTAMP}"

  if [[ -e "$target" || -L "$target" ]]; then
    log "Backing up $target -> $backup"
    run mv "$target" "$backup"
  fi
}

link_file() {
  local source="$1"
  local target="$2"
  local target_dir
  target_dir="$(dirname "$target")"

  run mkdir -p "$target_dir"

  if [[ -L "$target" && "$(readlink "$target")" == "$source" ]]; then
    log "Already linked: $target"
    return
  fi

  backup_path "$target"
  log "Linking $target -> $source"
  run ln -s "$source" "$target"
}

merge_into_local_file() {
  local source="$1"
  local target="$2"
  local original_target="$3"

  if [[ -e "$target" || -L "$target" ]]; then
    if [[ ! -f "$target" ]]; then
      warn "cannot merge shell configuration into non-file: $target"
      return 1
    fi

    log "Appending existing $original_target to $target"
    if (( DRY_RUN )); then
      return
    fi

    {
      printf '\n# >>> dotfiles: migrated from %s (%s) >>>\n' "$original_target" "$TIMESTAMP"
      cat "$source"
      printf '\n# <<< dotfiles: migrated from %s <<<\n' "$original_target"
    } >> "$target"
    return
  fi

  log "Preserving existing $original_target as $target"
  run cp "$source" "$target"
}

recover_shell_backup_if_needed() {
  local target="$1"
  local local_target="$2"
  local backup

  if [[ -e "$local_target" || -L "$local_target" ]]; then
    if [[ ! -f "$local_target" ]]; then
      warn "cannot recover shell configuration into non-file: $local_target"
      return 1
    fi
    return
  fi

  for backup in "$target".backup.*; do
    if [[ ! -f "$backup" ]]; then
      continue
    fi

    log "Recovering pre-install $target from $backup"
    merge_into_local_file "$backup" "$local_target" "$target"
    return
  done
}

merge_and_link_shell_file() {
  local source="$1"
  local target="$2"
  local local_target="$3"
  local backup="${target}.backup.${TIMESTAMP}"

  run mkdir -p "$(dirname "$target")" "$(dirname "$local_target")"

  if [[ -L "$target" && "$(readlink "$target")" == "$source" ]]; then
    recover_shell_backup_if_needed "$target" "$local_target"
    log "Already linked: $target"
    return
  fi

  if [[ -e "$target" || -L "$target" ]]; then
    if [[ ! -f "$target" ]]; then
      warn "cannot merge shell configuration from non-file: $target"
      return 1
    fi
    if [[ ( -e "$local_target" || -L "$local_target" ) && ! -f "$local_target" ]]; then
      warn "cannot merge shell configuration into non-file: $local_target"
      return 1
    fi

    backup_path "$target"
    if (( DRY_RUN )); then
      merge_into_local_file "$target" "$local_target" "$target"
    else
      merge_into_local_file "$backup" "$local_target" "$target"
    fi
  fi

  log "Linking $target -> $source"
  run ln -s "$source" "$target"
}

copy_example_if_missing() {
  local source="$1"
  local target="$2"

  if [[ -e "$target" || -L "$target" ]]; then
    log "Keeping existing local file: $target"
    return
  fi

  log "Creating local example: $target"
  run cp "$source" "$target"
}

write_git_identity_if_possible() {
  local target="$HOME/.gitconfig.local"
  local name=""
  local email=""

  if [[ -e "$target" || -L "$target" ]]; then
    return
  fi

  if (( DRY_RUN )) || [[ ! -t 0 || ! -t 1 ]]; then
    copy_example_if_missing "$REPO_DIR/local/gitconfig.local.example" "$target"
    return
  fi

  read -r -p "Git user.name (leave blank to use example file): " name
  read -r -p "Git user.email (leave blank to use example file): " email

  if [[ -z "$name" && -z "$email" ]]; then
    copy_example_if_missing "$REPO_DIR/local/gitconfig.local.example" "$target"
    return
  fi

  log "Creating $target"
  {
    printf '[user]\n'
    [[ -n "$name" ]] && printf '\tname = %s\n' "$name"
    [[ -n "$email" ]] && printf '\temail = %s\n' "$email"
  } > "$target"
  chmod 600 "$target"
}

install_homebrew_deps() {
  if command -v brew >/dev/null 2>&1; then
    log "Installing Homebrew dependencies"
    run brew bundle --file "$REPO_DIR/Brewfile" --no-upgrade
  else
    warn "Homebrew not found; skipping macOS package install"
  fi
}

install_homebrew_lang_deps() {
  if command -v brew >/dev/null 2>&1; then
    log "Installing Homebrew language dependencies"
    run brew bundle --file "$REPO_DIR/Brewfile.lang" --no-upgrade
  else
    warn "Homebrew not found; skipping macOS language package install"
  fi
}

install_apt_deps() {
  local required=(
    bash
    ca-certificates
    curl
    fzf
    git
    jq
    ripgrep
    shellcheck
    vim
    zsh
  )
  local optional=(
    eza
    gh
    git-delta
    shfmt
    universal-ctags
    zoxide
  )

  log "Installing apt dependencies"
  sudo_run apt-get update
  sudo_run apt-get install -y "${required[@]}"
  for package in "${optional[@]}"; do
    try_sudo_run apt-get install -y "$package"
  done
}

install_dnf_deps() {
  local required=(
    bash
    curl
    fzf
    git
    jq
    ripgrep
    ShellCheck
    vim-enhanced
    zsh
  )
  local optional=(
    ctags
    eza
    gh
    git-delta
    shfmt
    zoxide
  )

  log "Installing dnf dependencies"
  sudo_run dnf install -y "${required[@]}"
  for package in "${optional[@]}"; do
    try_sudo_run dnf install -y "$package"
  done
}

install_pacman_deps() {
  local required=(
    bash
    curl
    fzf
    git
    jq
    ripgrep
    shellcheck
    vim
    zsh
  )
  local optional=(
    ctags
    eza
    git-delta
    github-cli
    shfmt
    zoxide
  )

  log "Installing pacman dependencies"
  sudo_run pacman -Sy --needed --noconfirm "${required[@]}"
  for package in "${optional[@]}"; do
    try_sudo_run pacman -S --needed --noconfirm "$package"
  done
}

install_apt_lang_deps() {
  local optional=(
    black
    clang-format
    golang-go
    isort
    nodejs
    npm
    prettier
    python3-black
    python3-pip
  )

  log "Installing apt language dependencies"
  sudo_run apt-get update
  for package in "${optional[@]}"; do
    try_sudo_run apt-get install -y "$package"
  done
}

install_dnf_lang_deps() {
  local optional=(
    black
    clang-tools-extra
    golang
    isort
    nodejs
    npm
    prettier
  )

  log "Installing dnf language dependencies"
  for package in "${optional[@]}"; do
    try_sudo_run dnf install -y "$package"
  done
}

install_pacman_lang_deps() {
  local optional=(
    clang
    go
    nodejs
    npm
    prettier
    python-black
    python-isort
    stylua
  )

  log "Installing pacman language dependencies"
  for package in "${optional[@]}"; do
    try_sudo_run pacman -S --needed --noconfirm "$package"
  done
}

install_os_deps() {
  case "$(uname -s)" in
    Darwin)
      install_homebrew_deps
      ;;
    Linux)
      if command -v apt-get >/dev/null 2>&1; then
        install_apt_deps
      elif command -v dnf >/dev/null 2>&1; then
        install_dnf_deps
      elif command -v pacman >/dev/null 2>&1; then
        install_pacman_deps
      else
        warn "Unsupported Linux package manager; install packages from Brewfile manually"
      fi
      ;;
    *)
      warn "Unsupported OS: $(uname -s); install packages from Brewfile manually"
      ;;
  esac
}

install_language_deps() {
  case "$(uname -s)" in
    Darwin)
      install_homebrew_lang_deps
      ;;
    Linux)
      if command -v apt-get >/dev/null 2>&1; then
        install_apt_lang_deps
      elif command -v dnf >/dev/null 2>&1; then
        install_dnf_lang_deps
      elif command -v pacman >/dev/null 2>&1; then
        install_pacman_lang_deps
      else
        warn "Unsupported Linux package manager; install language tools manually"
      fi
      ;;
    *)
      warn "Unsupported OS: $(uname -s); install language tools manually"
      ;;
  esac
}

install_omz_plugin() {
  local name="$1"
  local url="$2"
  local dest="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/$name"

  if [[ -d "$dest" ]]; then
    log "Oh My Zsh plugin already exists: $name"
    return
  fi

  if ! command -v git >/dev/null 2>&1; then
    warn "git is required to install Oh My Zsh plugin: $name"
    return
  fi

  run mkdir -p "$(dirname "$dest")"
  log "Installing Oh My Zsh plugin: $name"
  run git clone --depth=1 "$url" "$dest"
}

install_vim_plug() {
  local plug="$HOME/.vim/autoload/plug.vim"

  if [[ -f "$plug" ]]; then
    log "vim-plug already exists"
    return
  fi

  if ! command -v curl >/dev/null 2>&1; then
    warn "curl is required to install vim-plug"
    return 1
  fi

  log "Installing vim-plug"
  run mkdir -p "$(dirname "$plug")"
  run curl -fLo "$plug" https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
}

install_vim_plugins() {
  if ! command -v vim >/dev/null 2>&1; then
    warn "vim is required to install Vim plugins"
    return
  fi

  if ! command -v node >/dev/null 2>&1; then
    warn "node is not installed; coc.nvim will install but LSP features need --with-langs or a user-managed Node.js"
  fi

  install_vim_plug
  run mkdir -p "$HOME/.vim/tmp"
  log "Installing Vim plugins"
  run vim -Nu "$REPO_DIR/home/.vimrc" -n -es "+PlugInstall --sync" +qa
}

install_language_runtime_tools() {
  if command -v go >/dev/null 2>&1 || (( DRY_RUN )); then
    log "Installing Go editor helper: goimports"
    try_run go install golang.org/x/tools/cmd/goimports@latest
  else
    warn "go is not installed; skipping goimports"
  fi
}

install_omz() {
  if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    if command -v git >/dev/null 2>&1; then
      log "Installing Oh My Zsh"
      run git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
    else
      warn "git is required to install Oh My Zsh"
    fi
  fi

  install_omz_plugin zsh-autosuggestions https://github.com/zsh-users/zsh-autosuggestions.git
  install_omz_plugin zsh-syntax-highlighting https://github.com/zsh-users/zsh-syntax-highlighting.git
  install_omz_plugin zsh-completions https://github.com/zsh-users/zsh-completions.git
}

install_deps() {
  install_os_deps
}

doctor() {
  for cmd in bash git zsh vim; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
      warn "$cmd is not installed"
    fi
  done

  if ! command -v delta >/dev/null 2>&1; then
    warn "delta is not installed; Git pager is configured for delta"
  fi

  if ! command -v node >/dev/null 2>&1; then
    warn "node is not installed; coc.nvim needs Node.js for language servers"
  fi
}

main() {
  if (( WITH_DEPS )); then
    install_deps
  fi

  if (( WITH_LANGS )); then
    install_language_deps
    install_language_runtime_tools
  fi

  if (( WITH_DEPS )); then
    install_vim_plugins
  fi

  if (( WITH_OMZ )); then
    install_omz
  fi

  merge_and_link_shell_file "$REPO_DIR/home/.zshrc" "$HOME/.zshrc" "$HOME/.zshrc.local.migrated"
  merge_and_link_shell_file "$REPO_DIR/home/.bashrc" "$HOME/.bashrc" "$HOME/.bashrc.local.migrated"
  merge_and_link_shell_file "$REPO_DIR/home/.bash_profile" "$HOME/.bash_profile" "$HOME/.bash_profile.local.migrated"
  link_file "$REPO_DIR/home/.shell_common" "$HOME/.shell_common"
  link_file "$REPO_DIR/home/.vimrc" "$HOME/.vimrc"
  link_file "$REPO_DIR/home/.gitconfig" "$HOME/.gitconfig"
  link_file "$REPO_DIR/home/.config/git/ignore" "$HOME/.config/git/ignore"

  run mkdir -p "$HOME/.vim/tmp"
  copy_example_if_missing "$REPO_DIR/local/zshrc.local.example" "$HOME/.zshrc.local"
  copy_example_if_missing "$REPO_DIR/local/bashrc.local.example" "$HOME/.bashrc.local"
  copy_example_if_missing "$REPO_DIR/local/bash_profile.local.example" "$HOME/.bash_profile.local"
  write_git_identity_if_possible
  doctor

  log "Done. Restart the shell or run: source ~/.zshrc"
}

main
