#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEST_HOME="$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-install-test.XXXXXX")"
trap 'rm -rf "$TEST_HOME"' EXIT

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

assert_contains() {
  local file="$1"
  local expected="$2"
  grep -Fq "$expected" "$file" || fail "$file does not contain: $expected"
}

assert_linked_to() {
  local target="$1"
  local source="$2"
  [[ -L "$target" ]] || fail "$target is not a symlink"
  [[ "$(readlink "$target")" == "$source" ]] || fail "$target does not link to $source"
}

printf 'export OLD_ZSHRC=1\n' > "$TEST_HOME/.zshrc"
printf '%s\n' \
  'export OLD_BASHRC=1' \
  'if [[ -r "$HOME/.bashrc.local" ]]; then source "$HOME/.bashrc.local"; fi' \
  > "$TEST_HOME/.bashrc"
printf 'export OLD_BASH_PROFILE=1\n' > "$TEST_HOME/.bash_profile"
printf 'export EXISTING_BASH_LOCAL=1\n' > "$TEST_HOME/.bashrc.local"
printf 'export EXISTING_BASH_MIGRATED=1\n' > "$TEST_HOME/.bashrc.local.migrated"

HOME="$TEST_HOME" bash "$REPO_DIR/install.sh" --dry-run >/dev/null
[[ ! -L "$TEST_HOME/.bashrc" ]] || fail 'dry-run changed the existing Bash configuration'
[[ ! -e "$TEST_HOME/.zshrc.local.migrated" ]] || fail 'dry-run created a migration file'
dry_run_backups=("$TEST_HOME/.bashrc".backup.*)
[[ ! -e "${dry_run_backups[0]}" ]] || fail 'dry-run created a backup'

HOME="$TEST_HOME" bash "$REPO_DIR/install.sh" >/dev/null

assert_linked_to "$TEST_HOME/.zshrc" "$REPO_DIR/home/.zshrc"
assert_linked_to "$TEST_HOME/.bashrc" "$REPO_DIR/home/.bashrc"
assert_linked_to "$TEST_HOME/.bash_profile" "$REPO_DIR/home/.bash_profile"
assert_contains "$TEST_HOME/.zshrc.local.migrated" 'export OLD_ZSHRC=1'
assert_contains "$TEST_HOME/.bashrc.local" 'export EXISTING_BASH_LOCAL=1'
assert_contains "$TEST_HOME/.bashrc.local.migrated" 'export EXISTING_BASH_MIGRATED=1'
assert_contains "$TEST_HOME/.bashrc.local.migrated" 'export OLD_BASHRC=1'
assert_contains "$TEST_HOME/.bashrc.local.migrated" '# >>> dotfiles: migrated from'
assert_contains "$TEST_HOME/.bash_profile.local.migrated" 'export OLD_BASH_PROFILE=1'

for name in .zshrc .bashrc .bash_profile; do
  backup=("$TEST_HOME/$name".backup.*)
  [[ -f "${backup[0]}" ]] || fail "backup missing for $name"
done

HOME="$TEST_HOME" bash "$REPO_DIR/install.sh" >/dev/null
[[ "$(grep -Fc 'export OLD_BASHRC=1' "$TEST_HOME/.bashrc.local.migrated")" == 1 ]] || \
  fail 'running the installer twice duplicated the migrated Bash configuration'

bash_values="$({
  HOME="$TEST_HOME" bash --noprofile --rcfile "$TEST_HOME/.bashrc" -ic \
    'printf "%s:%s:%s" "$OLD_BASHRC" "$EXISTING_BASH_LOCAL" "$EXISTING_BASH_MIGRATED"'
} 2>/dev/null)"
[[ "$bash_values" == '1:1:1' ]] || fail 'migrated and local Bash configuration was not loaded'

rm "$TEST_HOME/.zshrc.local.migrated"
HOME="$TEST_HOME" bash "$REPO_DIR/install.sh" >/dev/null
assert_contains "$TEST_HOME/.zshrc.local.migrated" 'export OLD_ZSHRC=1'

printf 'PASS: installer preserves existing shell configuration\n'
