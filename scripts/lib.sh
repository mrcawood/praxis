# Shared helpers for Praxis scripts. Source from the same directory tree.
# shellcheck shell=bash

praxis_root() {
  local here
  here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  cd "$here/.." && pwd
}

lock_get() {
  local key="$1"
  local file="${2:-$PRAXIS_ROOT/dependencies.lock}"
  awk -F= -v k="$key" '$1==k {print substr($0, index($0,"=")+1); exit}' "$file"
}

praxis_version() {
  tr -d '[:space:]' <"$PRAXIS_ROOT/VERSION"
}

speckit_pin_version() {
  lock_get spec_kit.version
}

speckit_pin_tag() {
  lock_get spec_kit.tag
}

speckit_install_cmd() {
  lock_get spec_kit.install
}

ensure_local_bin_path() {
  case ":$PATH:" in
    *:"$HOME/.local/bin":*) ;;
    *) PATH="$HOME/.local/bin:$PATH"; export PATH ;;
  esac
}

specify_bin() {
  ensure_local_bin_path
  command -v specify || true
}

installed_specify_version() {
  local bin json
  bin="$(specify_bin)"
  [[ -n "$bin" ]] || return 1
  json="$("$bin" version --features --json 2>/dev/null | tr -d '\r')" || return 1
  python3 -c 'import json,re,sys
raw=sys.stdin.read()
raw=re.sub(r"\x1b\[[0-9;]*m","",raw)
print(json.loads(raw)["version"])' <<<"$json"
}

snapshot_project() {
  local dir="${1:-.}"
  (
    cd "$dir" || exit 1
    printf 'specify_dir=%s\n' "$([[ -e .specify ]] && echo yes || echo no)"
    if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
      git status --porcelain=v1
    else
      printf 'not_a_git_work_tree\n'
    fi
  )
}

opt_in_file() {
  local root="$1"
  if [[ -f "$root/AGENTS.md" ]]; then
    printf '%s\n' "$root/AGENTS.md"
  elif [[ -f "$root/.cursor/AGENTS.md" ]]; then
    printf '%s\n' "$root/.cursor/AGENTS.md"
  elif [[ -f "$root/CLAUDE.md" ]]; then
    printf '%s\n' "$root/CLAUDE.md"
  fi
}

opt_in_version() {
  local root="$1"
  local file
  file="$(opt_in_file "$root" || true)"
  [[ -n "$file" ]] || { echo none; return 0; }
  if grep -qE 'adopts the (praxis )?hierarchical implementation workflow v0\.5' "$file"; then
    echo v0.5
  elif grep -qE 'adopts the (praxis )?hierarchical implementation workflow v0\.4' "$file"; then
    echo v0.4
  elif grep -qE 'adopts the (praxis )?hierarchical implementation workflow v0\.3' "$file"; then
    echo v0.3
  elif grep -qE 'adopts the (praxis )?hierarchical implementation workflow v0\.2' "$file"; then
    echo v0.2
  else
    echo none
  fi
}

SPEC_KIT_PLANNING_SKILLS=(
  speckit-constitution
  speckit-specify
  speckit-clarify
  speckit-plan
  speckit-checklist
  speckit-tasks
  speckit-analyze
)

verify_speckit_planning_skills() {
  local root="$1"
  local skill missing=0
  for skill in "${SPEC_KIT_PLANNING_SKILLS[@]}"; do
    if [[ ! -f "$root/.cursor/skills/${skill}/SKILL.md" ]]; then
      echo "speckit-init: missing expected skill: .cursor/skills/${skill}/SKILL.md" >&2
      missing=1
    fi
  done
  return "$missing"
}
