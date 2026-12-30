#!/usr/bin/env bash
# Temp-repo matrix for scripts/init.sh. Stubs specify and the remote provider.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
PRAXIS="$HERE/praxis"
EXPECTED_TAG="v$(tr -d '[:space:]' <"$HERE/../VERSION")"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/praxis-init-test.XXXXXX")"
export GIT_AUTHOR_NAME="Praxis Test" GIT_AUTHOR_EMAIL="test@example.invalid"
export GIT_COMMITTER_NAME="Praxis Test" GIT_COMMITTER_EMAIL="test@example.invalid"
STUB="$TMP/stub"; mkdir -p "$STUB" "$TMP/remotes"
cat >"$STUB/specify" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
if [[ "${1:-}" == "version" ]]; then
  printf '%s\n' '{"version":"1.0.1"}'
  exit 0
fi
if [[ "${1:-}" == "init" ]]; then
  mkdir -p .specify
  printf 'stub\n' >.specify/README.md
  printf '%s\n' "$*" >.specify/stub-args.txt
  integration=stub
  shift
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --integration) integration="${2:-stub}"; shift 2 ;;
      *) shift ;;
    esac
  done
  mkdir -p ".stub-skills/$integration"
  printf 'stub\n' >".stub-skills/$integration/SKILL.md"
  exit 0
fi
echo "unexpected specify args: $*" >&2
exit 1
EOF
cat >"$STUB/provider.sh" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
name="${1:?}"
base="${STUB_REMOTES:?}"
path="$base/$name.git"
if [[ ! -d "$path" ]]; then
  git init --bare -q "$path"
fi
printf '%s\n' "$path"
EOF
chmod +x "$STUB/specify" "$STUB/provider.sh"
export PATH="$STUB:$PATH"
export STUB_REMOTES="$TMP/remotes"

fail=0
pass() { echo "PASS $1"; }
bad() { echo "FAIL $1" >&2; fail=1; }
assert_contains() { # desc haystack needle
  if grep -qF -- "$3" <<<"$2"; then pass "$1"; else bad "$1 (missing: $3)"; fi
}
assert_not_contains() {
  if grep -qF -- "$3" <<<"$2"; then bad "$1 (unexpected: $3)"; else pass "$1"; fi
}
assert_eq() {
  if [[ "$2" == "$3" ]]; then pass "$1"; else bad "$1 (got '$2', want '$3')"; fi
}
mk_repo() {
  local d="$1"
  mkdir -p "$d"
  git -C "$d" init -q -b main
}
commit_all() {
  local d="$1" msg="${2:-seed}"
  git -C "$d" add -A
  git -C "$d" commit -q -m "$msg"
}

# 1. Detection in a non-git directory
D1="$TMP/nongit"
mkdir -p "$D1"
out="$(cd "$D1" && bash "$PRAXIS" init --dry-run --json)"
python3 - "$out" <<'PY' || bad "dry-run json detection"
import json, sys
d = json.loads(sys.argv[1])
assert d["mode"] == "dry-run" and d["ok"] is True
assert d["detected"]["is_git"] is False
assert d["detected"]["marker"] == "none"
assert d["detected"]["speckit"] is False
PY
pass "dry-run json reports non-git state"

# 2. Full onboarding of a non-git directory, then idempotent rerun
out="$(cd "$D1" && bash "$PRAXIS" init --init-git --opt-in --with-speckit --speckit-integration hermes --commit --yes)"
assert_contains "non-git init writes marker" "$(cat "$D1/AGENTS.md")" "adopts the praxis hierarchical implementation workflow v0.5"
[[ -d "$D1/.specify" ]] && pass "non-git init creates .specify" || bad "non-git init creates .specify"
assert_contains "speckit receives explicit integration" "$(cat "$D1/.specify/stub-args.txt")" "--integration hermes"
[[ -f "$D1/.stub-skills/hermes/SKILL.md" ]] && pass "non-git init creates integration files" || bad "non-git init missing integration files"
h1="$(git -C "$D1" rev-parse HEAD)"
out="$(bash "$HERE/opt-in-status.sh" "$D1")"
assert_contains "non-git init opt-in status" "$out" "marker=v0.5"
assert_contains "non-git init speckit status" "$out" "speckit_state=yes"
out="$(cd "$D1" && bash "$PRAXIS" init --init-git --opt-in --with-speckit --speckit-integration hermes --commit --yes)"
h2="$(git -C "$D1" rev-parse HEAD)"
assert_eq "rerun does not create a second commit" "$h1" "$h2"
if git -C "$D1" status --porcelain | grep -q .; then
  bad "with-speckit onboarding left changes uncommitted"
else
  pass "with-speckit onboarding committed integration files"
fi

# 3. Existing AGENTS.md without a marker is preserved
D2="$TMP/existing"
mk_repo "$D2"
printf '# Notes\n\nKeep this.\n' >"$D2/AGENTS.md"
commit_all "$D2"
out="$(cd "$D2" && bash "$PRAXIS" init --opt-in --yes)"
assert_contains "existing content preserved" "$(cat "$D2/AGENTS.md")" "Keep this."
assert_contains "marker appended" "$(cat "$D2/AGENTS.md")" "adopts the praxis hierarchical implementation workflow v0.5"
[[ ! -d "$D2/.specify" ]] && pass "opt-in alone does not create .specify" || bad "opt-in alone creates .specify"

# 4. Older marker is upgraded in place
D3="$TMP/older"
mk_repo "$D3"
printf 'adopts the praxis hierarchical implementation workflow v0.4\n' >"$D3/AGENTS.md"
commit_all "$D3"
out="$(cd "$D3" && bash "$PRAXIS" init --opt-in --yes)"
assert_contains "older marker upgraded" "$(cat "$D3/AGENTS.md")" "workflow v0.5"
assert_not_contains "older marker removed" "$(cat "$D3/AGENTS.md")" "workflow v0.4"
assert_eq "one marker line" "$(grep -c 'adopts the' "$D3/AGENTS.md")" "1"

# 5. Existing .specify is verified, not reinitialized
D4="$TMP/has-specify"
mk_repo "$D4"
mkdir -p "$D4/.specify"
printf 'stub\n' >"$D4/.specify/README.md"
commit_all "$D4"
out="$(cd "$D4" && bash "$PRAXIS" init --opt-in --with-speckit --speckit-integration hermes --yes 2>&1)"
assert_contains "existing speckit verified" "$out" "already initialized"
assert_contains "existing speckit state checked" "$out" "Spec Kit state is present"
assert_contains "marker written with existing speckit" "$(cat "$D4/AGENTS.md")" "workflow v0.5"

# 5b. Spec Kit requires an explicit integration
D4B="$TMP/missing-integration"
mk_repo "$D4B"
set +e
out="$(cd "$D4B" && bash "$PRAXIS" init --opt-in --with-speckit --yes 2>&1)"
rc=$?
set -e
[[ "$rc" -ne 0 ]] && pass "with-speckit without integration refused" || bad "with-speckit without integration allowed"
assert_contains "missing integration explains requirement" "$out" "--speckit-integration"
[[ ! -e "$D4B/.specify" ]] && pass "missing integration wrote no spec state" || bad "missing integration wrote spec state"

# 5c. Direct speckit-init requires an explicit integration
D4C="$TMP/speckit-direct"
mk_repo "$D4C"
set +e
out="$(cd "$D4C" && bash "$PRAXIS" speckit-init 2>&1)"
rc=$?
set -e
[[ "$rc" -ne 0 ]] && pass "direct speckit-init without integration refused" || bad "direct speckit-init without integration allowed"
assert_contains "direct speckit-init explains requirement" "$out" "--integration"
set +e
out="$(cd "$D4C" && bash "$PRAXIS" speckit-init --integration --help 2>&1)"
rc=$?
set -e
[[ "$rc" -ne 0 ]] && pass "speckit-init rejects flag as integration value" || bad "speckit-init accepted flag as integration value"
out="$(cd "$D4C" && PRAXIS_SPECKIT_INTEGRATION=codex bash "$PRAXIS" speckit-init 2>&1)"
[[ -d "$D4C/.specify" ]] && pass "speckit-init env fallback creates .specify" || bad "speckit-init env fallback missing .specify"
[[ -f "$D4C/.stub-skills/codex/SKILL.md" ]] && pass "speckit-init env fallback creates integration files" || bad "speckit-init env fallback missing integration files"

# 5d. Dry-run still rejects missing or flag-like integration values
D4D="$TMP/missing-integration-dry-run"
mk_repo "$D4D"
set +e
out="$(cd "$D4D" && bash "$PRAXIS" init --with-speckit --dry-run 2>&1)"
rc=$?
set -e
[[ "$rc" -ne 0 ]] && pass "dry-run without integration refused" || bad "dry-run without integration allowed"
set +e
out="$(cd "$D4D" && bash "$PRAXIS" init --with-speckit --speckit-integration --yes --dry-run 2>&1)"
rc=$?
set -e
[[ "$rc" -ne 0 ]] && pass "integration option rejects flag-like value" || bad "integration option accepted flag-like value"

# 6. Dirty worktree requires --allow-dirty
D5="$TMP/dirty"
mk_repo "$D5"
printf 'one\n' >"$D5/file.txt"
commit_all "$D5"
printf 'two\n' >>"$D5/file.txt"
set +e
out="$(cd "$D5" && bash "$PRAXIS" init --opt-in --yes 2>&1)"
rc=$?
set -e
[[ "$rc" -ne 0 ]] && pass "dirty worktree refused" || bad "dirty worktree not refused"
[[ ! -e "$D5/AGENTS.md" ]] && pass "dirty refusal wrote nothing" || bad "dirty refusal wrote marker"
out="$(cd "$D5" && bash "$PRAXIS" init --opt-in --allow-dirty --yes)"
assert_contains "allow-dirty writes marker" "$(cat "$D5/AGENTS.md")" "workflow v0.5"

# 7. Provider remote creation, commit, and push
D6="$TMP/newproj"
mkdir -p "$D6"
out="$(cd "$D6" && PRAXIS_REMOTE_PROVIDER_CMD="$STUB/provider.sh" \
  bash "$PRAXIS" init --init-git --create-remote --opt-in --with-speckit --speckit-integration hermes --commit --push --yes 2>&1)"
assert_eq "origin points at provider URL" "$(git -C "$D6" remote get-url origin)" "$TMP/remotes/newproj.git"
if git --git-dir="$TMP/remotes/newproj.git" rev-parse --verify main >/dev/null 2>&1; then
  pass "initial push reached remote"
else
  bad "initial push missing on remote"
fi
assert_contains "remote onboarding marker" "$(cat "$D6/AGENTS.md")" "workflow v0.5"

# 8. Pin submodule at the release tag from a local source repo
SRC="$TMP/pin-src"
mk_repo "$SRC"
printf 'pin source\n' >"$SRC/README.md"
commit_all "$SRC" "pin source"
git -C "$SRC" tag -a "$EXPECTED_TAG" -m "$EXPECTED_TAG"
D7="$TMP/pinned"
mk_repo "$D7"
printf 'seed\n' >"$D7/README.md"
commit_all "$D7"
out="$(cd "$D7" && PRAXIS_PIN_URL="$SRC" \
  GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=protocol.file.allow GIT_CONFIG_VALUE_0=always \
  bash "$PRAXIS" init --pin --opt-in --commit --yes 2>&1)"
assert_eq "submodule pin tag" "$(git -C "$D7/vendor/praxis" describe --tags --exact-match 2>/dev/null || true)" "$EXPECTED_TAG"
assert_contains "pin marker" "$(cat "$D7/AGENTS.md")" "workflow v0.5"
if git -C "$D7" status --porcelain | grep -q .; then
  bad "pin onboarding commit left changes"
else
  pass "pin onboarding committed cleanly"
fi

# 9. JSON run output
D8="$TMP/jsonrun"
mk_repo "$D8"
out="$(cd "$D8" && bash "$PRAXIS" init --opt-in --yes --json)"
python3 - "$out" <<'PY' || bad "json run output"
import json, sys
d = json.loads(sys.argv[1])
assert d["mode"] == "run" and d["ok"] is True
assert d["final"]["marker"] == "v0.5"
PY
pass "json run reports final marker"

# 10. README quickstart shape: fresh non-git project with --init-git, --pin, and --commit
D9="$TMP/quickstart"
mkdir -p "$D9"
out="$(cd "$D9" && PRAXIS_PIN_URL="$SRC" \
  GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=protocol.file.allow GIT_CONFIG_VALUE_0=always \
  bash "$PRAXIS" init --init-git --opt-in --pin --commit --yes 2>&1)"
assert_eq "quickstart pin tag" "$(git -C "$D9/vendor/praxis" describe --tags --exact-match 2>/dev/null || true)" "$EXPECTED_TAG"
assert_contains "quickstart marker" "$(cat "$D9/AGENTS.md")" "workflow v0.5"
[[ ! -d "$D9/.specify" ]] && pass "quickstart leaves Spec Kit optional" || bad "quickstart initializes Spec Kit"
if git -C "$D9" status --porcelain | grep -q .; then
  bad "quickstart left changes uncommitted"
else
  pass "quickstart leaves a clean repository"
fi

if [[ "$fail" -ne 0 ]]; then
  echo "praxis init tests: FAIL (temp dir $TMP)" >&2
  exit 1
fi
echo "praxis init tests: OK (temp dir $TMP)"
