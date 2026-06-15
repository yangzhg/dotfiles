#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if ! command -v rg >/dev/null 2>&1; then
  printf 'ripgrep is required: brew install ripgrep\n' >&2
  exit 2
fi

cd "$ROOT"

set +e
rg -n --hidden \
  --glob '!.git' \
  --glob '!scripts/check-secrets.sh' \
  -e 'BEGIN (RSA|OPENSSH|EC|DSA) PRIVATE KEY' \
  -e 'gh[pousr]_[A-Za-z0-9_]{20,}' \
  -e 'AKIA[0-9A-Z]{16}' \
  -e 'xox[baprs]-[A-Za-z0-9-]+' \
  -e '(?i)(password|passwd|secret|token|api[_-]?key)[[:space:]]*[:=][[:space:]]*["'\'']?[^[:space:]#"]{8,}' \
  .
status=$?
set -e

case "$status" in
  0)
    printf 'Potential secrets found. Review the matches above.\n' >&2
    exit 1
    ;;
  1)
    printf 'No obvious secrets found.\n'
    ;;
  *)
    exit "$status"
    ;;
esac
