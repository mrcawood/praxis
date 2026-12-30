#!/usr/bin/env bash
# Project onboarding for Praxis: deterministic engine plus an interactive TTY menu.
# Performs only selected operations. Does not commit or create remotes unless
# requested. All project writes show a diff or a readback.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib.sh
source "$HERE/lib.sh"
PRAXIS_ROOT="$(praxis_root)"

PROJECT_DIR="${PRAXIS_INIT_DIR:-$(pwd)}"
PROJECT_DIR="$(cd "$PROJECT_DIR" && pwd)"

OPT_IN=0
WITH_SPECKIT=0
SPECKIT_INTEGRATION="${PRAXIS_SPECKIT_INTEGRATION:-}"
PIN=0
INIT_GIT=0
CREATE_REMOTE=0
COMMIT=0
PUSH=0
ALLOW_DIRTY=0
DRY_RUN=0
YES=0
JSON=0
ACTIONS=()
SPECKIT_STATUS_BEFORE=""
SPECKIT_STATUS_AFTER=""
cleanup_status_files() {
  if [[ -n "${SPECKIT_STATUS_BEFORE:-}" ]]; then rm -f "${SPECKIT_STATUS_BEFORE:-}"; fi
  if [[ -n "${SPECKIT_STATUS_AFTER:-}" ]]; then rm -f "${SPECKIT_STATUS_AFTER:-}"; fi
}
trap cleanup_status_files EXIT

usage() {
  cat <<'EOF'
usage: praxis init [options]

Detect project state and perform selected onboarding operations.

Options:
  --opt-in          Write or upgrade the Praxis opt-in marker in AGENTS.md
  --with-speckit    Initialize Spec Kit in the repository (or verify existing)
  --speckit-integration <name>
                    Spec Kit harness integration used with --with-speckit
  --pin             Add the Praxis submodule pin at this release tag
  --init-git        Initialize a git repository when the directory is not one
  --create-remote   Create a remote through the configured provider command and add origin
  --commit          Commit only onboarding files
  --push            Push the current branch to origin after commit
  --allow-dirty     Allow a worktree with uncommitted changes
  --dry-run         Print detected state and the plan; change nothing
  --yes             Non-interactive: accept only the flags passed
  --json            Emit machine-readable JSON
  -h, --help        Show this help

Environment:
  PRAXIS_REMOTE_PROVIDER_CMD  executable called as: <cmd> <repo-name>
                              prints the remote URL on stdout. Falls back to
                              ~/.config/praxis/remote-provider when executable.
  PRAXIS_PIN_URL              override the submodule URL used by --pin
  PRAXIS_SPECKIT_INTEGRATION  integration name used with --with-speckit
  PRAXIS_INIT_DIR             target directory (default: current directory)
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --opt-in) OPT_IN=1 ;;
    --with-speckit) WITH_SPECKIT=1 ;;
    --speckit-integration)
      [[ $# -ge 2 && -n "$2" && "$2" != -* ]] || { echo "init: --speckit-integration requires a non-empty value" >&2; exit 2; }
      SPECKIT_INTEGRATION="$2"
      shift
      ;;
    --pin) PIN=1 ;;
    --init-git) INIT_GIT=1 ;;
    --create-remote) CREATE_REMOTE=1 ;;
    --commit) COMMIT=1 ;;
    --push) PUSH=1 ;;
    --allow-dirty) ALLOW_DIRTY=1 ;;
    --dry-run) DRY_RUN=1 ;;
    --yes) YES=1 ;;
    --json) JSON=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "init: unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

detect() {
  IS_GIT=0
  ROOT="$PROJECT_DIR"
  if git -C "$PROJECT_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    IS_GIT=1
    ROOT="$(git -C "$PROJECT_DIR" rev-parse --show-toplevel)"
  fi
  DIR_NAME="$(basename "$PROJECT_DIR")"
  BRANCH=""
  REMOTE=""
  DIRTY=0
  if [[ "$IS_GIT" -eq 1 ]]; then
    BRANCH="$(git -C "$ROOT" branch --show-current 2>/dev/null || true)"
    [[ -n "$BRANCH" ]] || BRANCH="detached"
    REMOTE="$(git -C "$ROOT" remote get-url origin 2>/dev/null || true)"
    if [[ -n "$(git -C "$ROOT" status --porcelain=v1 2>/dev/null || true)" ]]; then
      DIRTY=1
    fi
  fi
  MARKER_FILE="$(opt_in_file "$ROOT" || true)"
  MARKER="$(opt_in_version "$ROOT")"
  SPECKIT_STATE="no"
  [[ -d "$ROOT/.specify" ]] && SPECKIT_STATE="yes"
  PIN_STATE="absent"
  PIN_HEAD=""
  PIN_TAG=""
  if [[ -d "$ROOT/vendor/praxis" ]]; then
    if git -C "$ROOT/vendor/praxis" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
      PIN_STATE="present"
      PIN_HEAD="$(git -C "$ROOT/vendor/praxis" rev-parse --short HEAD 2>/dev/null || echo unknown)"
      PIN_TAG="$(git -C "$ROOT/vendor/praxis" describe --tags --exact-match 2>/dev/null || true)"
    else
      PIN_STATE="unmanaged"
    fi
  fi
  PROVIDER_CMD="${PRAXIS_REMOTE_PROVIDER_CMD:-}"
  if [[ -z "$PROVIDER_CMD" && -x "$HOME/.config/praxis/remote-provider" ]]; then
    PROVIDER_CMD="$HOME/.config/praxis/remote-provider"
  fi
  PROVIDER_AVAILABLE=0
  if [[ -n "$PROVIDER_CMD" ]]; then
    if [[ -x "$PROVIDER_CMD" ]] || command -v "$PROVIDER_CMD" >/dev/null 2>&1; then
      PROVIDER_AVAILABLE=1
    fi
  fi
  PRAXIS_VER="$(praxis_version)"
  EXPECTED_TAG="v$PRAXIS_VER"
  MARKER_VER="v${PRAXIS_VER%.*}"
  PIN_URL="${PRAXIS_PIN_URL:-$(git -C "$PRAXIS_ROOT" remote get-url origin 2>/dev/null || true)}"
}

detect

PLAN=()
if [[ "$INIT_GIT" -eq 1 && "$IS_GIT" -eq 0 ]]; then PLAN+=("git init in $PROJECT_DIR"); fi
if [[ "$CREATE_REMOTE" -eq 1 ]]; then PLAN+=("create remote through configured provider and add origin"); fi
if [[ "$PIN" -eq 1 ]]; then
  if [[ "$PIN_STATE" == "absent" ]]; then PLAN+=("add Praxis pin at $EXPECTED_TAG"); else PLAN+=("verify Praxis pin ($PIN_STATE $PIN_HEAD $PIN_TAG)"); fi
fi
if [[ "$OPT_IN" -eq 1 ]]; then
  if [[ "$MARKER" == "$MARKER_VER" ]]; then PLAN+=("opt-in marker already current ($MARKER)"); else PLAN+=("write opt-in marker $MARKER_VER to AGENTS.md"); fi
fi
if [[ "$WITH_SPECKIT" -eq 1 ]]; then
  if [[ "$SPECKIT_STATE" == "yes" ]]; then PLAN+=("verify existing Spec Kit state in .specify/"); else PLAN+=("initialize Spec Kit in .specify/ with integration $SPECKIT_INTEGRATION"); fi
fi
if [[ "$COMMIT" -eq 1 ]]; then PLAN+=("commit onboarding files"); fi
if [[ "$PUSH" -eq 1 ]]; then PLAN+=("push to origin"); fi

json_escape_list() {
  local first=1 item
  printf '['
  for item in "$@"; do
    [[ -n "$item" ]] || continue
    if [[ "$first" -eq 1 ]]; then first=0; else printf ','; fi
    printf '"%s"' "$(printf '%s' "$item" | sed 's/\\/\\\\/g; s/"/\\"/g')"
  done
  printf ']'
}

emit_json() {
  local mode="$1" ok="$2" actions=() a actions_json="[]"
  if [[ "$mode" == "dry-run" ]]; then
    if [[ "${#PLAN[@]}" -gt 0 ]]; then actions=("${PLAN[@]}"); fi
  elif [[ "${#ACTIONS[@]}" -gt 0 ]]; then
    actions=("${ACTIONS[@]}")
  fi
  if [[ "${#actions[@]}" -gt 0 ]]; then
    actions_json="$(json_escape_list "${actions[@]}")"
  fi
  local marker_final speckit_final pin_final changed=""
  marker_final="$(opt_in_version "$ROOT")"
  [[ -d "$ROOT/.specify" ]] && speckit_final="yes" || speckit_final="no"
  if [[ -d "$ROOT/vendor/praxis" ]] && git -C "$ROOT/vendor/praxis" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    pin_final="present"
  else
    pin_final="absent"
  fi
  if git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    changed="$(git -C "$ROOT" status --short 2>/dev/null || true)"
  fi
  python3 - "$mode" "$ok" "$ROOT" "$IS_GIT" "$BRANCH" "$REMOTE" "$DIRTY" "$MARKER" "$MARKER_FILE" "$SPECKIT_STATE" "$PIN_STATE" "$PIN_HEAD" "$PIN_TAG" "$PROVIDER_AVAILABLE" "$PRAXIS_VER" "$EXPECTED_TAG" "$marker_final" "$speckit_final" "$pin_final" "$changed" "$actions_json" <<'PY'
import json, sys
(mode, ok, root, is_git, branch, remote, dirty, marker, marker_file, speckit,
 pin_state, pin_head, pin_tag, provider, ver, tag, marker_final, speckit_final,
 pin_final, changed, actions_raw) = sys.argv[1:22]
print(json.dumps({
  "mode": mode,
  "ok": ok == "true",
  "detected": {
    "project_dir": root, "is_git": is_git == "1", "branch": branch,
    "remote": remote, "dirty": dirty == "1", "marker": marker,
    "marker_file": marker_file, "speckit": speckit == "yes",
    "pin_state": pin_state, "pin_head": pin_head, "pin_tag": pin_tag,
    "provider_available": provider == "1", "praxis_version": ver,
    "expected_pin_tag": tag
  },
  "actions": json.loads(actions_raw),
  "final": {
    "marker": marker_final, "speckit": speckit_final == "yes",
    "pin_state": pin_final, "changed_paths": [l for l in changed.splitlines() if l.strip()]
  }
}, indent=2))
PY
}

print_detection() {
  echo "Project: $ROOT"
  if [[ "$IS_GIT" -eq 1 ]]; then
    echo "Git: yes (branch $BRANCH, remote ${REMOTE:-none}, dirty $([[ "$DIRTY" -eq 1 ]] && echo yes || echo no))"
  else
    echo "Git: no"
  fi
  echo "Marker: $MARKER${MARKER_FILE:+ ($MARKER_FILE)}"
  echo "Spec Kit: $SPECKIT_STATE"
  echo "Praxis pin: $PIN_STATE${PIN_HEAD:+ ($PIN_HEAD${PIN_TAG:+ $PIN_TAG})}"
  echo "Provider: $([[ "$PROVIDER_AVAILABLE" -eq 1 ]] && echo configured || echo unavailable)"
}

if [[ "$WITH_SPECKIT" -eq 1 && -z "$SPECKIT_INTEGRATION" ]]; then
  echo "init: --with-speckit requires --speckit-integration <name> (or PRAXIS_SPECKIT_INTEGRATION)" >&2
  exit 2
fi

if [[ "$DRY_RUN" -eq 1 ]]; then
  if [[ "$JSON" -eq 1 ]]; then
    emit_json dry-run true
  else
    print_detection
    echo "Plan:"
    if [[ "${#PLAN[@]}" -eq 0 ]]; then echo "  (no actions selected)"; else printf '  - %s\n' "${PLAN[@]}"; fi
  fi
  exit 0
fi

NO_OP_SELECTED=0
if [[ "$OPT_IN" -eq 0 && "$WITH_SPECKIT" -eq 0 && "$PIN" -eq 0 && "$INIT_GIT" -eq 0 && "$CREATE_REMOTE" -eq 0 ]]; then
  NO_OP_SELECTED=1
fi

if [[ "$YES" -eq 0 && -t 0 && -t 1 ]]; then
  # Interactive collection. Preselect opt-in; Spec Kit is an explicit toggle.
  print_detection
  echo
  if [[ "$IS_GIT" -eq 0 ]]; then
    read -r -p "No git repository in $PROJECT_DIR. Initialize one? [Y/n] " ans
    case "${ans:-y}" in
      [Nn]*) INIT_GIT=0 ;;
      *) INIT_GIT=1 ;;
    esac
    if [[ "$PROVIDER_AVAILABLE" -eq 1 ]]; then
      read -r -p "Create remote repository for $DIR_NAME via the configured provider? [y/N] " ans
      case "$ans" in
        [Yy]*) CREATE_REMOTE=1; INIT_GIT=1 ;;
        *) CREATE_REMOTE=0 ;;
      esac
    fi
  fi
  if [[ "$IS_GIT" -eq 1 && "$DIRTY" -eq 1 && "$ALLOW_DIRTY" -eq 0 ]]; then
    read -r -p "Worktree has uncommitted changes. Continue and leave unrelated changes untouched? [y/N] " ans
    case "$ans" in
      [Yy]*) ALLOW_DIRTY=1 ;;
      *) echo "init: aborted (dirty worktree)" >&2; exit 1 ;;
    esac
  fi
  OPT_IN=1
  WITH_SPECKIT=0
  PIN=0
  if [[ "$IS_GIT" -eq 1 && -z "$REMOTE" && "$PROVIDER_AVAILABLE" -eq 1 ]]; then
    CREATE_REMOTE=0
  fi
  if [[ "$INIT_GIT" -eq 1 ]]; then COMMIT=1; else COMMIT=0; fi
  PUSH=0
  if [[ "$IS_GIT" -eq 0 && "$INIT_GIT" -eq 0 ]]; then WITH_SPECKIT=0; fi
  while true; do
    echo
    echo "Select onboarding operations (toggle numbers, c to confirm, q to abort):"
    echo " 1 [$([[ "$OPT_IN" -eq 1 ]] && echo x || echo ' ')] Opt this project into Praxis (writes marker in AGENTS.md; enables praxis-run)"
    echo " 2 [$([[ "$WITH_SPECKIT" -eq 1 ]] && echo x || echo ' ')] Initialize Spec Kit (creates .specify/; requires an integration)"
    if [[ "$PIN_STATE" == "absent" ]]; then
      echo " 3 [$([[ "$PIN" -eq 1 ]] && echo x || echo ' ')] Add Praxis pin as submodule at $EXPECTED_TAG"
    else
      echo " 3 [ ] Praxis pin already present at ${PIN_TAG:-$PIN_HEAD} (no action)"
    fi
    if [[ "$PROVIDER_AVAILABLE" -eq 1 && "$IS_GIT" -eq 1 && -z "$REMOTE" ]]; then
      echo " 4 [$([[ "$CREATE_REMOTE" -eq 1 ]] && echo x || echo ' ')] Create remote repository and attach origin"
    fi
    echo " 5 [$([[ "$COMMIT" -eq 1 ]] && echo x || echo ' ')] Commit onboarding changes"
    echo " 6 [$([[ "$PUSH" -eq 1 ]] && echo x || echo ' ')] Push to origin after commit"
    read -r -p "Choice: " choice
    case "$choice" in
      1) if [[ "$OPT_IN" -eq 1 ]]; then OPT_IN=0; else OPT_IN=1; fi ;;
      2) if [[ "$WITH_SPECKIT" -eq 1 ]]; then
           WITH_SPECKIT=0
         else
           WITH_SPECKIT=1
           read -r -p "Spec Kit integration name (see specify init --help)${SPECKIT_INTEGRATION:+ [$SPECKIT_INTEGRATION]}: " speckit_answer
           if [[ -n "${speckit_answer:-}" ]]; then SPECKIT_INTEGRATION="$speckit_answer"; fi
           while [[ -z "$SPECKIT_INTEGRATION" ]]; do
             read -r -p "Spec Kit integration name is required: " SPECKIT_INTEGRATION || exit 2
           done
         fi ;;
      3) if [[ "$PIN_STATE" == "absent" ]]; then if [[ "$PIN" -eq 1 ]]; then PIN=0; else PIN=1; fi; fi ;;
      4) if [[ "$PROVIDER_AVAILABLE" -eq 1 && -z "$REMOTE" ]]; then if [[ "$CREATE_REMOTE" -eq 1 ]]; then CREATE_REMOTE=0; else CREATE_REMOTE=1; fi; fi ;;
      5) if [[ "$COMMIT" -eq 1 ]]; then COMMIT=0; else COMMIT=1; fi ;;
      6) if [[ "$PUSH" -eq 1 ]]; then PUSH=0; else PUSH=1; fi ;;
      c|C) break ;;
      q|Q) echo "init: aborted"; exit 0 ;;
      *) echo "init: choose a number, c, or q" ;;
    esac
  done
  echo
  echo "Planned operations:"
  echo "  opt-in: $([[ "$OPT_IN" -eq 1 ]] && echo yes || echo no)"
  speckit_plan="no"
  if [[ "$WITH_SPECKIT" -eq 1 ]]; then
    speckit_plan="yes"
    if [[ -n "$SPECKIT_INTEGRATION" ]]; then speckit_plan="$speckit_plan ($SPECKIT_INTEGRATION)"; fi
  fi
  echo "  speckit: $speckit_plan"
  echo "  pin: $([[ "$PIN" -eq 1 ]] && echo yes || echo no)"
  echo "  init-git: $([[ "$INIT_GIT" -eq 1 ]] && echo yes || echo no)"
  echo "  create-remote: $([[ "$CREATE_REMOTE" -eq 1 ]] && echo yes || echo no)"
  echo "  commit: $([[ "$COMMIT" -eq 1 ]] && echo yes || echo no)"
  echo "  push: $([[ "$PUSH" -eq 1 ]] && echo yes || echo no)"
  read -r -p "Proceed? [Y/n] " ans
  case "${ans:-y}" in
    [Nn]*) echo "init: aborted"; exit 0 ;;
  esac
  YES=1
fi

if [[ "$YES" -eq 0 && "$NO_OP_SELECTED" -eq 1 ]]; then
  echo "init: no operations selected; pass flags or run interactively on a TTY" >&2
  exit 2
fi
if [[ "$YES" -eq 0 && ! -t 0 ]]; then
  echo "init: non-interactive run requires --yes with explicit flags" >&2
  exit 2
fi
if [[ "$WITH_SPECKIT" -eq 1 && -z "$SPECKIT_INTEGRATION" ]]; then
  echo "init: --with-speckit requires --speckit-integration <name> (or PRAXIS_SPECKIT_INTEGRATION)" >&2
  exit 2
fi
if [[ "$WITH_SPECKIT" -eq 1 && "$IS_GIT" -eq 0 && "$INIT_GIT" -eq 0 ]]; then
  echo "init: --with-speckit requires a git repository (or --init-git)" >&2
  exit 2
fi
if [[ "$CREATE_REMOTE" -eq 1 ]]; then
  if [[ "$PROVIDER_AVAILABLE" -eq 0 ]]; then
    echo "init: --create-remote requires a configured provider command" >&2
    exit 1
  fi
  if [[ "$IS_GIT" -eq 0 && "$INIT_GIT" -eq 0 ]]; then
    echo "init: --create-remote requires a git repository (or --init-git)" >&2
    exit 2
  fi
fi
if [[ "$PIN" -eq 1 && "$PIN_STATE" == "absent" && "$IS_GIT" -eq 0 && "$INIT_GIT" -eq 0 ]]; then
  echo "init: --pin requires a git repository (or --init-git)" >&2
  exit 2
fi
if [[ "$IS_GIT" -eq 1 && "$DIRTY" -eq 1 && "$ALLOW_DIRTY" -eq 0 ]]; then
  echo "init: worktree has uncommitted changes; commit/stash them or pass --allow-dirty" >&2
  exit 1
fi

if [[ "$JSON" -eq 0 ]]; then
  print_detection
  if [[ "${#PLAN[@]}" -gt 0 ]]; then
    echo "Plan:"
    printf '  - %s\n' "${PLAN[@]}"
  fi
  echo
fi

# --- Execution engine -------------------------------------------------------
ok=true
if [[ "$INIT_GIT" -eq 1 && "$IS_GIT" -eq 0 ]]; then
  git -C "$PROJECT_DIR" init -b main >/dev/null
  IS_GIT=1
  ROOT="$PROJECT_DIR"
  BRANCH="main"
  ACTIONS+=("git init in $PROJECT_DIR")
  [[ "$JSON" -eq 1 ]] || echo "action: initialized git repository in $ROOT"
fi

if [[ "$CREATE_REMOTE" -eq 1 ]]; then
  if git -C "$ROOT" remote get-url origin >/dev/null 2>&1; then
    echo "init: origin remote already exists; refusing to replace it" >&2
    exit 1
  fi
  repo_name="$(printf '%s' "$DIR_NAME" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9._-]/-/g')"
  if ! url="$("$PROVIDER_CMD" "$repo_name")"; then
    echo "init: remote provider failed for $repo_name" >&2
    exit 1
  fi
  if [[ -z "$url" ]]; then
    echo "init: remote provider returned an empty URL" >&2
    exit 1
  fi
  git -C "$ROOT" remote add origin "$url"
  ACTIONS+=("created remote $url and added origin")
  [[ "$JSON" -eq 1 ]] || echo "action: added origin $url"
fi

if [[ "$PIN" -eq 1 ]]; then
  if [[ "$PIN_STATE" == "present" ]]; then
    ACTIONS+=("pin already present at ${PIN_HEAD}${PIN_TAG:+ $PIN_TAG}")
    [[ "$JSON" -eq 1 ]] || echo "action: pin already present at ${PIN_HEAD}${PIN_TAG:+ $PIN_TAG}"
  elif [[ "$PIN_STATE" == "unmanaged" ]]; then
    echo "init: $ROOT/vendor/praxis exists but is not a git checkout; refusing" >&2
    exit 1
  else
    if [[ -z "$PIN_URL" ]]; then
      echo "init: no pin URL available; set PRAXIS_PIN_URL or configure a git remote" >&2
      exit 1
    fi
    GIT_TERMINAL_PROMPT=0 git -C "$ROOT" submodule add "$PIN_URL" vendor/praxis >/dev/null
    if ! git -C "$ROOT/vendor/praxis" checkout "$EXPECTED_TAG" >/dev/null 2>&1; then
      git -C "$ROOT/vendor/praxis" fetch --tags origin >/dev/null 2>&1 || true
      if ! git -C "$ROOT/vendor/praxis" checkout "$EXPECTED_TAG" >/dev/null 2>&1; then
        echo "init: unable to checkout pin tag $EXPECTED_TAG" >&2
        exit 1
      fi
    fi
    ACTIONS+=("added Praxis pin at $EXPECTED_TAG")
    [[ "$JSON" -eq 1 ]] || echo "action: added Praxis pin at $EXPECTED_TAG"
  fi
fi

if [[ "$OPT_IN" -eq 1 ]]; then
  marker_now="$(opt_in_version "$ROOT")"
  marker_file_now="$(opt_in_file "$ROOT" || true)"
  if [[ "$marker_now" == "$MARKER_VER" ]]; then
    ACTIONS+=("opt-in marker already current at $marker_now")
    [[ "$JSON" -eq 1 ]] || echo "action: opt-in marker already current ($marker_now)"
  elif [[ "$marker_now" != "none" && -n "$marker_file_now" ]]; then
    if [[ -L "$marker_file_now" ]]; then
      echo "init: marker file is a symlink; refusing to rewrite: $marker_file_now" >&2
      exit 1
    fi
    python3 - "$marker_file_now" "${MARKER_VER#v}" <<'PY'
import re, sys
path, ver = sys.argv[1], sys.argv[2]
text = open(path, encoding="utf-8").read()
new = re.sub(
    r"adopts the (praxis )?hierarchical implementation workflow v0\.[0-9]+",
    f"adopts the praxis hierarchical implementation workflow v{ver}",
    text,
    count=1,
)
open(path, "w", encoding="utf-8").write(new)
PY
    ACTIONS+=("upgraded opt-in marker to $MARKER_VER in $marker_file_now")
    [[ "$JSON" -eq 1 ]] || echo "action: upgraded opt-in marker to $MARKER_VER in $marker_file_now"
  else
    target="$ROOT/AGENTS.md"
    if [[ -L "$target" ]]; then
      echo "init: AGENTS.md is a symlink; refusing to write" >&2
      exit 1
    fi
    marker_line="adopts the praxis hierarchical implementation workflow $MARKER_VER"
    if [[ -f "$target" ]]; then
      if [[ -s "$target" && "$(tail -c 1 "$target" | wc -l)" -eq 0 ]]; then
        printf '\n' >> "$target"
      fi
      printf '\n## Praxis\n\n%s\n' "$marker_line" >> "$target"
    else
      printf '%s\n' "$marker_line" > "$target"
    fi
    ACTIONS+=("wrote opt-in marker to $target")
    [[ "$JSON" -eq 1 ]] || echo "action: wrote opt-in marker to $target"
  fi
fi

if [[ "$WITH_SPECKIT" -eq 1 && "$COMMIT" -eq 1 ]]; then
  SPECKIT_STATUS_BEFORE="$(mktemp "${TMPDIR:-/tmp}/praxis-status-before.XXXXXX")"
  git -C "$ROOT" status --porcelain=v1 -z --untracked-files=all >"$SPECKIT_STATUS_BEFORE" 2>/dev/null || true
fi

if [[ "$WITH_SPECKIT" -eq 1 ]]; then
  spec_ok=1
  if [[ "$JSON" -eq 1 ]]; then
    if ! ( cd "$ROOT" && bash "$HERE/bootstrap.sh" >/dev/null 2>&1 ); then spec_ok=0; fi
    if [[ "$spec_ok" -eq 1 ]] && ! ( cd "$ROOT" && PRAXIS_SPECKIT_INTEGRATION="$SPECKIT_INTEGRATION" bash "$HERE/speckit-init.sh" >/dev/null 2>&1 ); then spec_ok=0; fi
  else
    if ! ( cd "$ROOT" && bash "$HERE/bootstrap.sh" ); then spec_ok=0; fi
    if [[ "$spec_ok" -eq 1 ]] && ! ( cd "$ROOT" && PRAXIS_SPECKIT_INTEGRATION="$SPECKIT_INTEGRATION" bash "$HERE/speckit-init.sh" ); then spec_ok=0; fi
  fi
  if [[ "$spec_ok" -ne 1 ]]; then
    echo "init: Spec Kit initialization failed (bootstrap or speckit-init)" >&2
    ok=false
  else
    ACTIONS+=("spec kit initialized or verified in $ROOT with integration $SPECKIT_INTEGRATION")
    [[ "$JSON" -eq 1 ]] || echo "action: Spec Kit initialized or verified with integration $SPECKIT_INTEGRATION"
  fi
fi

if [[ -n "$SPECKIT_STATUS_BEFORE" ]]; then
  SPECKIT_STATUS_AFTER="$(mktemp "${TMPDIR:-/tmp}/praxis-status-after.XXXXXX")"
  git -C "$ROOT" status --porcelain=v1 -z --untracked-files=all >"$SPECKIT_STATUS_AFTER" 2>/dev/null || true
fi

if [[ "$COMMIT" -eq 1 && "$ok" == "true" ]]; then
  if [[ "$IS_GIT" -eq 0 ]]; then
    echo "init: --commit requires a git repository" >&2
    exit 2
  fi
  paths=()
  [[ -f "$ROOT/AGENTS.md" ]] && paths+=("AGENTS.md")
  [[ -f "$ROOT/.gitmodules" ]] && paths+=(".gitmodules")
  [[ -d "$ROOT/vendor/praxis" ]] && paths+=("vendor/praxis")
  [[ -d "$ROOT/.specify" ]] && paths+=(".specify")
  if [[ -n "$SPECKIT_STATUS_BEFORE" && -n "$SPECKIT_STATUS_AFTER" ]]; then
    while IFS= read -r -d '' new_path; do paths+=("$new_path"); done < <(python3 -c 'import sys
def paths(p):
    return {r[3:] for r in open(p, "rb").read().split(b"\0") if len(r) >= 4}
for item in sorted(paths(sys.argv[2]) - paths(sys.argv[1])):
    sys.stdout.buffer.write(item + b"\0")' "$SPECKIT_STATUS_BEFORE" "$SPECKIT_STATUS_AFTER")
  fi
  if [[ "${#paths[@]}" -gt 0 ]]; then
    git -C "$ROOT" add -- "${paths[@]}"
  fi
  if git -C "$ROOT" diff --cached --quiet; then
    ACTIONS+=("commit skipped: nothing staged")
    [[ "$JSON" -eq 1 ]] || echo "action: commit skipped (nothing staged)"
  else
    git -C "$ROOT" commit -q -m "chore: initialize praxis project onboarding"
    ACTIONS+=("committed onboarding files")
    [[ "$JSON" -eq 1 ]] || echo "action: committed onboarding files"
  fi
fi

if [[ "$PUSH" -eq 1 && "$ok" == "true" ]]; then
  if [[ "$IS_GIT" -eq 0 ]]; then
    echo "init: --push requires a git repository" >&2
    exit 2
  fi
  if ! git -C "$ROOT" remote get-url origin >/dev/null 2>&1; then
    echo "init: --push requires an origin remote" >&2
    exit 2
  fi
  git -C "$ROOT" push -q -u origin HEAD
  ACTIONS+=("pushed to origin")
  [[ "$JSON" -eq 1 ]] || echo "action: pushed to origin"
fi

# --- Validation -------------------------------------------------------------
marker_final="$(opt_in_version "$ROOT")"
if [[ "$OPT_IN" -eq 1 && "$marker_final" == "none" ]]; then
  ok=false
  echo "init: validation failed: opt-in marker missing after write" >&2
fi
if [[ "$WITH_SPECKIT" -eq 1 ]]; then
  if [[ ! -d "$ROOT/.specify" ]] || ! verify_speckit_state "$ROOT" >/dev/null 2>&1; then
    ok=false
    echo "init: validation failed: Spec Kit state in .specify/ is missing" >&2
  fi
fi
if [[ "$PIN" -eq 1 && "$PIN_STATE" == "absent" ]]; then
  if [[ ! -d "$ROOT/vendor/praxis" ]]; then
    ok=false
    echo "init: validation failed: Praxis pin missing" >&2
  fi
fi

if [[ "$JSON" -eq 1 ]]; then
  emit_json run "$ok"
else
  echo
  echo "== Validation =="
  bash "$HERE/opt-in-status.sh" "$ROOT"
  if [[ "$IS_GIT" -eq 1 ]]; then
    echo "changed:"
    git -C "$ROOT" status --short || true
  fi
  if [[ "$marker_final" != "none" ]]; then
    echo "next: invoke praxis-run with the implementation objective"
  else
    echo "next: run praxis init --opt-in --yes to opt in, or continue without Praxis"
  fi
fi

if [[ "$ok" != "true" ]]; then
  exit 1
fi
exit 0
