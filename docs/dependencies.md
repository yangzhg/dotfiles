# Dependencies

The installer keeps dependencies split by intent.

## Default Install

`./install.sh` only links dotfiles and creates local override examples. It does
not install OS packages, language runtimes, Oh My Zsh, or Vim plugins.

## Base Tools

`./install.sh --with-deps` installs shell/editor utilities and Vim plugins.

Base tools include Git, GitHub CLI, Vim, delta, eza, fzf, zoxide, jq, ripgrep,
ctags, shellcheck, and shfmt where available on the current OS.

This layer intentionally excludes language runtimes such as Go and Node.js.

## Language Tools

`./install.sh --with-langs` installs optional language runtimes and formatters
for Vim LSP and ALE fixers.

This layer includes Node.js, Go, Python formatters, Prettier, clang-format,
stylua, and a best-effort goimports install when Go is available.

## Oh My Zsh

`./install.sh --with-omz` installs Oh My Zsh and optional Zsh plugins.

The Zsh config works without Oh My Zsh; it loads Oh My Zsh only when present.
