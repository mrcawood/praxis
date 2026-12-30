#!/usr/bin/env bash
# Structural and contract checks for the released Praxis v0.5 tree and the
# preserved v0.4, v0.3, and v0.2 protocols. Does not activate any harness or
# project.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib.sh
source "$HERE/lib.sh"
PRAXIS_ROOT="$(praxis_root)"
fail=0
note() { echo "$*"; }
bad() { echo "FAIL: $*" >&2; fail=1; }

V03="$PRAXIS_ROOT/protocol/hierarchical-implementation-v0.3.md"
V04="$PRAXIS_ROOT/protocol/hierarchical-implementation-v0.4.md"
V05="$PRAXIS_ROOT/protocol/hierarchical-implementation-v0.5.md"

need=(
  VERSION
  dependencies.lock
  protocol/hierarchical-implementation-v0.2.md
  protocol/hierarchical-implementation-v0.3.md
  protocol/hierarchical-implementation-v0.4.md
  protocol/hierarchical-implementation-v0.5.md
  skills/supervisor/SKILL.md
  skills/coordinator/SKILL.md
  skills/worker/SKILL.md
  skills/reviewer/SKILL.md
  skills/planner/SKILL.md
  skills/git-operator/SKILL.md
  skills/join-verifier/SKILL.md
  skills/praxis-run/SKILL.md
  skills/praxis-init/SKILL.md
  adapters/hermes/README.md
  adapters/hermes/templates/worker-brief.md
  adapters/hermes/templates/reviewer-brief.md
  adapters/hermes/templates/planner-brief.md
  adapters/hermes/templates/git-operator-brief.md
  adapters/hermes/templates/join-verifier-brief.md
  adapters/cursor/README.md
  adapters/cursor/agents/praxis-coordinator.md
  adapters/cursor/agents/praxis-worker.md
  adapters/cursor/agents/praxis-reviewer.md
  adapters/cursor/agents/praxis-planner.md
  adapters/cursor/agents/praxis-git-operator.md
  adapters/cursor/agents/praxis-join-verifier.md
  adapters/devin-cli/README.md
  adapters/devin-cli/agents/praxis-supervisor.md
  adapters/devin-cli/agents/praxis-coordinator.md
  adapters/devin-cli/agents/praxis-worker.md
  adapters/devin-cli/agents/praxis-reviewer.md
  adapters/devin-cli/agents/praxis-planner.md
  adapters/devin-cli/agents/praxis-git-operator.md
  adapters/devin-cli/agents/praxis-join-verifier.md
  adapters/devin-cli/skills/praxis-supervisor-role/SKILL.md
  adapters/devin-cli/skills/praxis-coordinator-role/SKILL.md
  adapters/devin-cli/skills/praxis-worker-role/SKILL.md
  adapters/devin-cli/skills/praxis-reviewer-role/SKILL.md
  adapters/devin-cli/skills/praxis-planner-role/SKILL.md
  adapters/devin-cli/skills/praxis-git-operator-role/SKILL.md
  adapters/devin-cli/skills/praxis-join-verifier-role/SKILL.md
  adapters/opencode/README.md
  adapters/opencode/agents/praxis-supervisor.md
  adapters/opencode/agents/praxis-coordinator.md
  adapters/opencode/agents/praxis-worker.md
  adapters/opencode/agents/praxis-reviewer.md
  adapters/opencode/agents/praxis-planner.md
  adapters/opencode/agents/praxis-git-operator.md
  adapters/opencode/agents/praxis-join-verifier.md
  adapters/opencode/skills/praxis-supervisor-role/SKILL.md
  adapters/opencode/skills/praxis-coordinator-role/SKILL.md
  adapters/opencode/skills/praxis-worker-role/SKILL.md
  adapters/opencode/skills/praxis-reviewer-role/SKILL.md
  adapters/opencode/skills/praxis-planner-role/SKILL.md
  adapters/opencode/skills/praxis-git-operator-role/SKILL.md
  adapters/opencode/skills/praxis-join-verifier-role/SKILL.md
  adapters/spec-kit/README.md
  docs/proposals/v0.4-proposal.md
  docs/proposals/v0.5-proposal.md
  docs/drills/v0.4-drill.md
  docs/usage-modes.md
  LICENSE
  ACKNOWLEDGMENTS.md
  README.md
  examples/work-package-template.md
  examples/fixtures/AGENTS.md
  examples/fixtures/v0.4/AGENTS.md
  examples/fixtures/v0.4-drill/AGENTS.md
  examples/fixtures/v0.5/AGENTS.md
  examples/fixtures/v0.4-drill/specs/001-cart/spec.md
  examples/fixtures/v0.4-drill/specs/001-cart/tasks.md
  examples/fixtures/existing-spec/AGENTS.md
  examples/fixtures/existing-spec/spec.md
  examples/fixtures/speckit-without-praxis/.specify/README.md
  scripts/bootstrap.sh
  scripts/speckit-init.sh
  scripts/init.sh
  scripts/test-praxis-init.sh
  scripts/praxis
  scripts/install-praxis-opencode.sh
  scripts/install-praxis-devin-cli.sh
)
for f in "${need[@]}"; do
  [[ -f "$PRAXIS_ROOT/$f" ]] || bad "missing: $f"
done

core_skills=(supervisor coordinator worker reviewer)
assignable_skills=(planner git-operator join-verifier)
role_skills=("${core_skills[@]}" "${assignable_skills[@]}")

skill_dirs=()
while IFS= read -r skill_dir; do
  skill_dirs+=("$skill_dir")
done < <(find "$PRAXIS_ROOT/skills" -mindepth 1 -maxdepth 1 -type d | sort)
if [[ "${#skill_dirs[@]}" -ne 9 ]]; then
  bad "expected nine skill directories (seven roles plus praxis-run and praxis-init), found ${#skill_dirs[@]}"
fi
for skill in "${role_skills[@]}"; do
  [[ -f "$PRAXIS_ROOT/skills/$skill/SKILL.md" ]] || bad "missing skill $skill"
  grep -q 'disable-model-invocation: true' "$PRAXIS_ROOT/skills/$skill/SKILL.md" \
    || bad "role skill $skill missing disable-model-invocation"
  grep -q 'Do not' "$PRAXIS_ROOT/skills/$skill/SKILL.md" \
    || bad "role skill $skill missing a Do not section"
done
[[ -f "$PRAXIS_ROOT/skills/praxis-run/SKILL.md" ]] || bad "missing entry skill praxis-run"
if grep -q 'disable-model-invocation: true' "$PRAXIS_ROOT/skills/praxis-run/SKILL.md"; then
  bad "praxis-run must remain model-invocable"
fi
if grep -q 'disable-model-invocation: true' "$PRAXIS_ROOT/skills/praxis-init/SKILL.md"; then
  bad "praxis-init must remain model-invocable"
fi
for needle in '--dry-run' '--json' '--yes' 'praxis init'; do
  grep -q -- "$needle" "$PRAXIS_ROOT/skills/praxis-init/SKILL.md" \
    || bad "praxis-init skill missing: $needle"
done
grep -q 'praxis-coordinator' "$PRAXIS_ROOT/skills/supervisor/SKILL.md" \
  || bad "supervisor skill must launch praxis-coordinator"
grep -q 'praxis-planner' "$PRAXIS_ROOT/skills/supervisor/SKILL.md" \
  || bad "supervisor skill must be able to invoke praxis-planner"
grep -q 'praxis-reviewer' "$PRAXIS_ROOT/skills/coordinator/SKILL.md" \
  || bad "coordinator skill must launch praxis-reviewer"
grep -q 'praxis-git-operator' "$PRAXIS_ROOT/skills/coordinator/SKILL.md" \
  || bad "coordinator skill must request praxis-git-operator"
grep -q 'praxis-join-verifier' "$PRAXIS_ROOT/skills/coordinator/SKILL.md" \
  || bad "coordinator skill must commission praxis-join-verifier"
grep -q 'praxis-planner' "$PRAXIS_ROOT/skills/coordinator/SKILL.md" \
  || bad "coordinator skill must be able to invoke praxis-planner"
grep -q 'Do not launch other roles' "$PRAXIS_ROOT/skills/worker/SKILL.md" \
  || bad "worker skill must not launch other roles"
grep -q 'Do not launch other roles' "$PRAXIS_ROOT/skills/reviewer/SKILL.md" \
  || bad "reviewer skill must not launch other roles"
grep -q 'praxis-supervisor' "$PRAXIS_ROOT/skills/praxis-run/SKILL.md" \
  || bad "praxis-run must hand T1-T3 to praxis-supervisor"
for tier in 'T0 direct' 'T1 package' 'T2 program' 'T3 high rigor'; do
  grep -q "$tier" "$PRAXIS_ROOT/skills/praxis-run/SKILL.md" \
    || bad "praxis-run missing tier: $tier"
done
grep -q 'readonly: true' "$PRAXIS_ROOT/adapters/cursor/agents/praxis-reviewer.md" \
  || bad "cursor reviewer agent must be readonly"
grep -q 'readonly: true' "$PRAXIS_ROOT/adapters/cursor/agents/praxis-join-verifier.md" \
  || bad "cursor join verifier agent must be readonly"
adapter_roles="supervisor coordinator worker reviewer planner git-operator join-verifier"
for role in $adapter_roles; do
  for harness in devin-cli opencode; do
    grep -q 'hierarchical-implementation-v0\.5' \
      "$PRAXIS_ROOT/adapters/$harness/agents/praxis-$role.md" \
      || bad "$harness agent praxis-$role must load protocol v0.5"
    grep -q 'hierarchical implementation workflow v0\.5' \
      "$PRAXIS_ROOT/adapters/$harness/skills/praxis-$role-role/SKILL.md" \
      || bad "$harness skill wrapper praxis-$role-role must name v0.5"
  done
done
for role in coordinator worker reviewer planner git-operator join-verifier; do
  grep -q 'hierarchical-implementation-v0\.5' \
    "$PRAXIS_ROOT/adapters/cursor/agents/praxis-$role.md" \
    || bad "cursor agent praxis-$role must load protocol v0.5"
done
for entry in praxis-run praxis-init; do
  grep -q "$entry" "$PRAXIS_ROOT/scripts/install-praxis-opencode.sh" \
    || bad "opencode installer must install $entry"
  grep -q "$entry" "$PRAXIS_ROOT/scripts/install-praxis-devin-cli.sh" \
    || bad "devin installer must install $entry"
done
grep -q 'delegate_task' "$PRAXIS_ROOT/adapters/hermes/README.md" \
  || bad "hermes adapter must document delegate_task dispatch"
grep -q 'praxis-worker' "$PRAXIS_ROOT/adapters/hermes/README.md" \
  || bad "hermes adapter must map role skills"
grep -q 'fingerprint' "$PRAXIS_ROOT/adapters/hermes/README.md" \
  || bad "hermes adapter must document the immutability check"
while IFS= read -r d; do
  base="$(basename "$d")"
  case "$base" in
    supervisor|coordinator|worker|reviewer|planner|git-operator|join-verifier|praxis-run|praxis-init) ;;
    *) bad "unexpected public skill directory: $base" ;;
  esac
done < <(find "$PRAXIS_ROOT/skills" -mindepth 1 -maxdepth 1 -type d)

ver="$(praxis_version)"
[[ "$ver" == "0.5.0" ]] || bad "VERSION must be 0.5.0 (got $ver)"
grep -q 'This document is \*\*v0\.3\*\*' "$V03" \
  || bad "protocol v0.3 missing version sentence"
grep -q 'This document is \*\*v0\.2\*\*' \
  "$PRAXIS_ROOT/protocol/hierarchical-implementation-v0.2.md" \
  || bad "released v0.2 protocol was rewritten"
grep -q 'adopts the praxis hierarchical implementation workflow v0.3' "$V03" \
  || bad "protocol missing v0.3 opt-in marker text"

grep -q 'This document is \*\*v0\.4\*\*' "$V04" \
  || bad "protocol v0.4 missing version sentence"
grep -q 'Normative protocol' "$V04" \
  || bad "protocol v0.4 must state it is normative"
grep -q 'adopts the praxis hierarchical implementation workflow v0.4' "$V04" \
  || bad "protocol v0.4 missing v0.4 opt-in marker text"
grep -q 'no cross-worker messaging' "$V04" \
  || bad "protocol v0.4 missing parallel no-messaging rule"
grep -q 'silently lower' "$V04" \
  || bad "protocol v0.4 missing raise-never-lower rule"
grep -q 'CONFIRM' "$V04" \
  || bad "protocol v0.4 missing scoped-confirmation verdict"
grep -q 'cannot nest dispatch' "$V04" \
  || bad "protocol v0.4 missing one-level dispatch allowance"
grep -q 'Immutability gate' "$V04" \
  || bad "protocol v0.4 missing reviewer immutability gate"
for role in 'Planner' 'Git operator' 'Join verifier'; do
  grep -q "$role" "$V04" || bad "protocol v0.4 missing role: $role"
done
for tier in T0 T1 T2 T3; do
  grep -q "$tier" "$V04" || bad "protocol v0.4 missing tier reference: $tier"
done
grep -q 'tasks.md` MUST NOT become worker assignments' "$V04" \
  || bad "protocol v0.4: tasks.md must remain advisory"
grep -q 'Do not create `.specify/`' "$V04" \
  || bad "protocol v0.4 must forbid bootstrap creating .specify/"

grep -q 'This document is \*\*v0\.5\*\*' "$V05" \
  || bad "protocol v0.5 missing version sentence"
grep -q 'Normative protocol' "$V05" \
  || bad "protocol v0.5 must state it is normative"
grep -q 'adopts the praxis hierarchical implementation workflow v0.5' "$V05" \
  || bad "protocol v0.5 missing v0.5 opt-in marker text"
grep -q 'v0.4, v0.3, and v0.2 markers activate v0.5' "$V05" \
  || bad "protocol v0.5 missing older-marker activation text"
grep -q 'Selecting one option MUST NOT silently perform the other' "$V05" \
  || bad "protocol v0.5 missing composite-consent clarification"
grep -q 'scripts/init.sh' "$V05" \
  || bad "protocol v0.5 must document praxis init"
grep -q 'praxis init' "$V05" \
  || bad "protocol v0.5 must name praxis init"
for needle in '--opt-in' '--with-speckit' '--speckit-integration' '--dry-run' '--json' 'PRAXIS_REMOTE_PROVIDER_CMD'; do
  grep -q -- "$needle" "$PRAXIS_ROOT/scripts/init.sh" \
    || bad "init.sh missing: $needle"
done
grep -q 'init)' "$PRAXIS_ROOT/scripts/praxis" \
  || bad "praxis dispatcher missing init"

[[ "$(lock_get spec_kit.upstream)" == "github/spec-kit" ]] || bad "lock upstream"
[[ "$(lock_get spec_kit.cli)" == "specify" ]] || bad "lock cli"
[[ "$(lock_get spec_kit.version)" == "1.0.1" ]] || bad "lock version"
[[ "$(lock_get spec_kit.tag)" == "v1.0.1" ]] || bad "lock tag"
[[ "$(lock_get spec_kit.source)" == git+https://github.com/github/spec-kit.git@v1.0.1 ]] \
  || bad "lock source"
if grep -q '^spec_kit.integration=' "$PRAXIS_ROOT/dependencies.lock"; then
  bad "lock must not pin a harness integration"
fi

grep -q -- '--ignore-agent-tools' "$PRAXIS_ROOT/scripts/speckit-init.sh" \
  || bad "speckit-init must pass --ignore-agent-tools"
grep -q 'verify_speckit_state' "$PRAXIS_ROOT/scripts/speckit-init.sh" \
  || bad "speckit-init must verify Spec Kit state"
grep -q -- '--integration' "$PRAXIS_ROOT/scripts/speckit-init.sh" \
  || bad "speckit-init must pass --integration"
grep -q -- '--integration <name> is required' "$PRAXIS_ROOT/scripts/speckit-init.sh" \
  || bad "speckit-init must require an explicit integration"
if grep -q 'speckit-init' "$PRAXIS_ROOT/scripts/bootstrap.sh"; then
  bad "bootstrap must not call speckit-init"
fi

grep -q '/speckit.implement' "$V03" \
  || bad "protocol v0.3 should mention /speckit.implement"
grep -q 'tasks.md` MUST NOT become worker assignments' "$V03" \
  || bad "protocol v0.3: tasks.md must remain advisory"

if grep -RqiE 'Requires spec-kit project structure' "$PRAXIS_ROOT/skills"; then
  bad "Praxis role skills must not copy Spec Kit skill bodies"
fi
if find "$PRAXIS_ROOT/skills" -iname '*speckit*' | grep -q .; then
  bad "Praxis skills/ must not contain Spec Kit skill copies"
fi

fix="$PRAXIS_ROOT/examples/fixtures"
[[ ! -e "$fix/existing-spec/.specify" ]] || bad "existing-spec fixture must not have .specify/"
[[ -f "$fix/existing-spec/spec.md" ]] || bad "existing-spec needs spec.md"
out="$(bash "$HERE/opt-in-status.sh" "$fix/existing-spec")"
echo "$out" | grep -q 'praxis_opt_in=yes' || bad "existing-spec should opt in"
echo "$out" | grep -q 'speckit_state=no' || bad "existing-spec should have no speckit state"

out="$(bash "$HERE/opt-in-status.sh" "$fix/speckit-without-praxis")"
echo "$out" | grep -q 'praxis_opt_in=no' || bad ".specify/ must not activate Praxis"
echo "$out" | grep -q 'speckit_state=yes' || bad "speckit-without-praxis needs .specify/"

out="$(bash "$HERE/opt-in-status.sh" "$fix")"
echo "$out" | grep -q 'praxis_opt_in=yes' || bad "v0.2 fixture AGENTS.md should still opt in"
echo "$out" | grep -q 'marker=v0.2' || bad "examples/fixtures marker should be v0.2"

out="$(bash "$HERE/opt-in-status.sh" "$fix/v0.4")"
echo "$out" | grep -q 'praxis_opt_in=yes' || bad "v0.4 fixture AGENTS.md should opt in"
echo "$out" | grep -q 'marker=v0.4' || bad "v0.4 fixture marker should be v0.4"
echo "$out" | grep -q 'speckit_state=no' || bad "v0.4 fixture should have no speckit state"

out="$(bash "$HERE/opt-in-status.sh" "$fix/v0.4-drill")"
echo "$out" | grep -q 'praxis_opt_in=yes' || bad "v0.4-drill fixture should opt in"
echo "$out" | grep -q 'marker=v0.4' || bad "v0.4-drill marker should be v0.4"
echo "$out" | grep -q 'speckit_state=no' || bad "v0.4-drill should have no speckit state"

out="$(bash "$HERE/opt-in-status.sh" "$fix/v0.5")"
echo "$out" | grep -q 'praxis_opt_in=yes' || bad "v0.5 fixture AGENTS.md should opt in"
echo "$out" | grep -q 'marker=v0.5' || bad "v0.5 fixture marker should be v0.5"
echo "$out" | grep -q 'speckit_state=no' || bad "v0.5 fixture should have no speckit state"

if [[ "${1:-}" == "--require-cli" ]]; then
  bash "$HERE/bootstrap.sh" --check-only || bad "bootstrap --check-only failed"
fi

if [[ "$fail" -ne 0 ]]; then
  exit 1
fi
echo "praxis v0.5 validate: OK"
