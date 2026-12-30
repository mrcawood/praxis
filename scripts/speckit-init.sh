#!/usr/bin/env bash
# Explicit Spec Kit initialization for the current repository only.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib.sh
source "$HERE/lib.sh"
PRAXIS_ROOT="$(praxis_root)"

INTEGRATION="${PRAXIS_SPECKIT_INTEGRATION:-}"

usage() {
  cat <<'EOF'
usage: speckit-init.sh --integration <name>

Initialize Spec Kit in the current git repository for the named harness
integration. Run `specify init --help` for available integration names.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --integration)
      [[ $# -ge 2 && -n "$2" && "$2" != -* ]] || { echo "speckit-init: --integration requires a non-empty value" >&2; exit 2; }
      INTEGRATION="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "speckit-init: unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ -z "$INTEGRATION" ]]; then
  echo "speckit-init: --integration <name> is required (or set PRAXIS_SPECKIT_INTEGRATION)" >&2
  echo "speckit-init: run 'specify init --help' for available integration names" >&2
  exit 2
fi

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
  git -C "$PROJECT_DIR" status --porcelain=v1 -- .specify 2>/dev/null || true
  if ! verify_speckit_state "$PROJECT_DIR"; then
    echo "speckit-init: existing .specify/ is incomplete; fix it or remove .specify/ and re-run" >&2
    exit 1
  fi
  echo "speckit-init: Spec Kit state is present"
  exit 0
fi

bash "$HERE/bootstrap.sh" --check-only

ensure_local_bin_path
bin="$(specify_bin)"
before="$(git status --porcelain=v1)"

cmd=(
  "$bin" init --here
  --integration "$INTEGRATION"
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

if ! verify_speckit_state "$PROJECT_DIR"; then
  exit 1
fi
echo "speckit-init: Spec Kit state is present"
