#!/usr/bin/env bash
# Report whether a project has opted into Praxis. .specify/ is ignored.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib.sh
source "$HERE/lib.sh"
PRAXIS_ROOT="$(praxis_root)"
ROOT="${1:-.}"
ROOT="$(cd "$ROOT" && pwd)"
marker="$(opt_in_version "$ROOT")"
if [[ "$marker" == none ]]; then
  printf 'praxis_opt_in=no\nmarker=none\n'
else
  printf 'praxis_opt_in=yes\nmarker=%s\n' "$marker"
fi
if [[ -d "$ROOT/.specify" ]]; then
  printf 'speckit_state=yes\n'
else
  printf 'speckit_state=no\n'
fi
if [[ -f "$ROOT/spec.md" || -f "$ROOT/docs/spec.md" || -d "$ROOT/specs" ]]; then
  printf 'existing_spec=yes\n'
else
  printf 'existing_spec=no\n'
fi
