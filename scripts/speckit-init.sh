#!/usr/bin/env bash
# Explicit Spec Kit initialization for the current repository only.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib.sh
source "$HERE/lib.sh"
PRAXIS_ROOT="$(praxis_root)"

PROJECT_DIR="$(pwd)"
if ! git -C "$PROJECT_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "speckit-init: current directory is not a git repository" >&2
  exit 1
fi
PROJECT_DIR="$(git -C "$PROJECT_DIR" rev-parse --show-toplevel)"
cd "$PROJECT_DIR"

if [[ -e "$PROJECT_DIR/.specify" ]]; then
  echo "speckit-init: Spec Kit already initialized; refusing to reinitialize"
  echo "speckit-init: existing path: $PROJECT_DIR/.specify"
  git -C "$PROJECT_DIR" status --porcelain=v1 -- .specify .cursor/skills 2>/dev/null || true
  if ! verify_speckit_planning_skills "$PROJECT_DIR"; then
    echo "speckit-init: existing .specify/ is incomplete; fix skills or remove .specify/ and re-run" >&2
    exit 1
  fi
  echo "speckit-init: Cursor Spec Kit planning skills are present"
  exit 0
fi

bash "$HERE/bootstrap.sh" --check-only

ensure_local_bin_path
bin="$(specify_bin)"
integration="$(lock_get spec_kit.integration)"
before="$(git status --porcelain=v1)"

cmd=(
  "$bin" init --here
  --integration "$integration"
  --non-interactive
  --force
  --ignore-agent-tools
)
echo "speckit-init: running: ${cmd[*]}"
"${cmd[@]}"

after="$(git status --porcelain=v1)"
echo "speckit-init: project-local files created or changed:"
if [[ "$before" == "$after" ]]; then
  echo "  (git porcelain unchanged; listing new untracked may still exist)"
  git status --porcelain=v1
else
  git status --porcelain=v1
fi

if ! verify_speckit_planning_skills "$PROJECT_DIR"; then
  exit 1
fi
echo "speckit-init: Cursor Spec Kit planning skills are present"
