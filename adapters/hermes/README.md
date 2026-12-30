# Hermes adapter

Maps Praxis hierarchical implementation capabilities to Hermes Agent skills
and `delegate_task` subagents. It does **not** activate Praxis. Activation is
a project-local opt-in marker (protocol §12).

Hermes is the default harness for this methodology. Its subagent model is
one level: `delegate_task` children cannot call `delegate_task` themselves,
and a child receives the brief and the shared toolset rather than a separate
system prompt. The adapter therefore applies role personas through skill
loading plus the brief, and treats the operator-facing context as supervisor
and coordinator under protocol §4 and §5. That allowance is recorded in the
run.

## Install (operator)

Hermes discovers skills from the roots listed under `skills.external_dirs` in
`~/.hermes/config.yaml` and from profile skill directories. Copy or symlink
each skill directory under its Praxis skill name:

```text
praxis/skills/coordinator    ->  <hermes skills root>/praxis-coordinator
praxis/skills/supervisor     ->  <hermes skills root>/praxis-supervisor
praxis/skills/worker         ->  <hermes skills root>/praxis-worker
praxis/skills/reviewer       ->  <hermes skills root>/praxis-reviewer
praxis/skills/planner        ->  <hermes skills root>/praxis-planner
praxis/skills/git-operator   ->  <hermes skills root>/praxis-git-operator
praxis/skills/join-verifier  ->  <hermes skills root>/praxis-join-verifier
praxis/skills/praxis-run     ->  <hermes skills root>/praxis-run
praxis/skills/praxis-init    ->  <hermes skills root>/praxis-init
```

Do not overwrite other skills. Start a fresh Hermes session after install so
skill discovery sees the new directories.

`praxis-run` and `praxis-init` stay model-invocable. Role skills keep
`disable-model-invocation: true` and are loaded explicitly by the role child.
Do not install a v0.5 skill set into a profile that is serving projects still
pinned to a v0.4 or older Praxis checkout; the role skills reference the protocol file
of their own version.

## Operator onboarding

`praxis init` is the project onboarding script. In a Hermes session the
operator-facing context loads `praxis-init` and drives the engine
non-interactively:

1. `bash <praxis>/scripts/praxis init --dry-run --json` to inspect state.
2. Present detected state and selectable operations with their effects; ask
   the operator to confirm each.
3. Apply only confirmed options with explicit flags and `--yes`, for example
   `praxis init --opt-in --yes`. If Spec Kit is also confirmed, add
   `--with-speckit --speckit-integration <name>` using the integration name
   reported by `specify init --help`. `--yes` never implies defaults.
4. Read back the validation block and run `praxis opt-in-status`.

Do not run the interactive menu from a Hermes session; it requires a TTY and
is for a human terminal. `praxis-run` stays strict: a missing marker means
inactive, and onboarding goes through `praxis-init`.

## Dispatch model

Record this in the run: "Hermes cannot nest dispatch; operator-facing context
acts as supervisor and coordinator under protocol §4."

| Praxis role | Hermes mapping |
|---|---|
| Supervisor and coordinator | The operator-facing session, after loading `praxis-run` or `praxis-supervisor` and `praxis-coordinator` |
| Worker | Fresh `delegate_task` child, one per work package, in its assigned worktree |
| Reviewer | Fresh `delegate_task` child, never a resumed worker |
| Planner | Fresh child when the spec or plan is invalidated |
| Git operator | Fresh child for commits, merges, and pull requests on accepted packages |
| Join verifier | Fresh read-only child on the integrated tree (T2 and T3) |

Briefs are in `templates/`:

```text
worker-brief.md
reviewer-brief.md
planner-brief.md
git-operator-brief.md
join-verifier-brief.md
```

Each brief names the role skill to load, the assignment path, the workspace or
revision, the posture, and the required return fields. Children do not see the
parent conversation, so everything they need goes in `goal` and `context`.

`delegate_task` children cannot call `delegate_task`, `clarify`, `memory`, or
`cronjob`. The parent owns those. Fan out parallel workers with one
`delegate_task` call carrying several tasks, only for ready, write-disjoint
packages, and name each child's worktree path in its brief.

## Role loading during pre-release drills

Before a role skill set is installed in the Hermes skills catalog, brief the
child with the absolute path of the role `SKILL.md` in the Praxis checkout
("Read and follow `<absolute path>`"). After install, name the skill ("Load
skill `praxis-worker` and follow it"). Require the return to cite the protocol
sections followed so skill loading is visible in the evidence.

## Immutability check

Hermes has no per-child read-only tool policy. Reviewer and join-verifier
read-only posture is instructed, and the parent verifies it:

1. Before launching the reviewer or join verifier, record in the run evidence:
   `git -C <repo> rev-parse HEAD` plus `sha256sum` of the assignment, worker
   return, and reviewed surface files.
2. After the child returns, recompute the same values.
3. Any difference in the revision or the reviewed surface files invalidates
   the review or join verdict. Record it as a finding and do not adopt the
   result.
4. The only path allowed to change during review is the designated return
   path outside the reviewed surface. Test probe caches (`__pycache__` and
   similar) are not part of the surface; briefs tell children to use
   `PYTHONDONTWRITEBYTECODE=1`. Do not treat unrelated untracked cache entries
   as a surface change, and do not hash raw `git status` as the gate.

This is the protocol §6.4 gate applied to a harness that cannot enforce
read-only with permissions.

## Capability map

| Protocol capability (§4) | Hermes mapping |
|---|---|
| Fresh context | `delegate_task` child |
| Delegated execution | Coordinator writes the assignment into the repository, then launches a child |
| Child dispatch | `delegate_task`, one level; combined supervisor and coordinator per §4 |
| Isolated workspace | One git worktree per parallel work package, absolute path in the brief |
| Independent review | Fresh child, reviewer skill, parent immutability check |
| Durable evidence | Assignment, return, verdict, and fingerprint records in the repository or named evidence path |
| Serialized merge | Git operator child |
| Tool access | Child shares the host toolset of the parent |

## Limits

- No nested dispatch. Supervisor and coordinator share the operator-facing
  context under §4.
- No tool-level read-only enforcement for a child. Use the immutability check.
- Children inherit the parent model unless pinned. Model selection is outside
  protocol scope.
- No credential or permission isolation between parent and child. Do not
  delegate a role that must not hold a credential the parent holds.
- If a Hermes build lacks a capability in protocol §4, stop and report the
  limitation. Do not simulate the role inline.
