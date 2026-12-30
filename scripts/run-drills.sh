#!/usr/bin/env bash
# Disposable-repo drills for Praxis v0.3. Use /tmp only.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib.sh
source "$HERE/lib.sh"
PRAXIS_ROOT="$(praxis_root)"
WORKDIR="$(mktemp -d /tmp/praxis-v0.3-drills.XXXXXX)"
cleanup() { rm -rf "$WORKDIR"; }
trap cleanup EXIT
fail=0
bad() { echo "DRILL FAIL: $*" >&2; fail=1; }
ok() { echo "DRILL OK: $*"; }

echo "drills workdir: $WORKDIR"
bash "$HERE/validate.sh"

# 1. Bootstrap does not mutate a repo without Spec Kit state.
repo1="$WORKDIR/bootstrap-repo"
mkdir -p "$repo1"
git -C "$repo1" init -q
printf 'scratch\n' >"$repo1/README"
git -C "$repo1" add README
git -C "$repo1" -c user.email=drill@example.test -c user.name=drill commit -q -m init
before="$(snapshot_project "$repo1")"
( cd "$repo1" && bash "$HERE/bootstrap.sh" )
after="$(snapshot_project "$repo1")"
[[ "$before" == "$after" ]] || bad "bootstrap changed project porcelain"
[[ ! -e "$repo1/.specify" ]] || bad "bootstrap created .specify/"
ok "bootstrap leaves project unchanged and installs/validates specify"

# 2. Explicit speckit-init on a disposable project.
repo2="$WORKDIR/speckit-init-repo"
mkdir -p "$repo2"
git -C "$repo2" init -q
printf 'scratch\n' >"$repo2/README"
git -C "$repo2" add README
git -C "$repo2" -c user.email=drill@example.test -c user.name=drill commit -q -m init
( cd "$repo2" && bash "$HERE/speckit-init.sh" )
[[ -d "$repo2/.specify" ]] || bad "speckit-init did not create .specify/"
for skill in "${SPEC_KIT_PLANNING_SKILLS[@]}"; do
  [[ -f "$repo2/.cursor/skills/${skill}/SKILL.md" ]] \
    || bad "missing $skill after speckit-init"
done
out="$(bash "$HERE/opt-in-status.sh" "$repo2")"
echo "$out" | grep -q 'praxis_opt_in=no' || bad "speckit-init must not opt in Praxis"
# idempotent refuse/no-op
( cd "$repo2" && bash "$HERE/speckit-init.sh" )
ok "explicit speckit-init creates Cursor planning skills without Praxis opt-in"

# 3. Existing spec, Praxis opt-in, no .specify: supervisor gate would proceed.
repo3="$WORKDIR/existing-spec"
cp -a "$PRAXIS_ROOT/examples/fixtures/existing-spec" "$repo3"
git -C "$repo3" init -q
git -C "$repo3" add .
git -C "$repo3" -c user.email=drill@example.test -c user.name=drill commit -q -m fixture
out="$(bash "$HERE/opt-in-status.sh" "$repo3")"
echo "$out" | grep -q 'praxis_opt_in=yes' || bad "existing-spec fixture inactive"
echo "$out" | grep -q 'speckit_state=no' || bad "existing-spec unexpectedly has .specify"
echo "$out" | grep -q 'existing_spec=yes' || bad "existing-spec fixture missing spec.md"
ok "existing specification with Praxis opt-in and no .specify is active"

# 4. Spec Kit without Praxis remains inactive.
repo4="$WORKDIR/speckit-only"
cp -a "$PRAXIS_ROOT/examples/fixtures/speckit-without-praxis" "$repo4"
git -C "$repo4" init -q
git -C "$repo4" add .
git -C "$repo4" -c user.email=drill@example.test -c user.name=drill commit -q -m fixture
out="$(bash "$HERE/opt-in-status.sh" "$repo4")"
echo "$out" | grep -q 'praxis_opt_in=no' || bad "speckit-only fixture activated Praxis"
ok "initialized Spec Kit without Praxis marker stays inactive"

if [[ "$fail" -ne 0 ]]; then
  exit 1
fi
echo "praxis v0.3 drills: OK"
