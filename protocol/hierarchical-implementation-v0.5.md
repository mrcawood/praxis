# Praxis — Hierarchical Implementation Workflow v0.5

Normative protocol. This repository contains no project-specific state and no
private infrastructure inventory. Reconstruct active work from the target
project.

The released v0.4, v0.3, and v0.2 protocols remain in
`hierarchical-implementation-v0.4.md`,
`hierarchical-implementation-v0.3.md`, and
`hierarchical-implementation-v0.2.md`. v0.5 keeps the v0.4 authority model and
work-package contract. It adds an explicit operator-confirmed project
onboarding contract (`praxis init`) and clarifies how composite opt-in and
Spec Kit initialization records separate selections.

Changes to role authority or lifecycle semantics SHOULD bump the protocol
version.

## 1. Purpose

Translate an approved implementation objective into bounded work. Delegate
implementation without losing project-level control. Review completed work
independently. Manage correction loops. Preserve an authority hierarchy.
Operate across fresh agent contexts and more than one coding harness.

Run a one-line change and a multi-package program through the same protocol,
with behavior scaled to risk rather than fixed at one review weight.

Praxis does not define project initialization, specification authoring, or
domain methodology. A valid Praxis installation MUST make the pinned Spec Kit
CLI available (§17). Creating Spec Kit project state (`.specify/`) remains
optional and explicit (§18). An optional Spec Kit front end MAY enrich the
contract the supervisor consumes. The path Existing specification →
Supervisor does not require `.specify/`.

## 2. Scope

In scope: four core roles (supervisor, coordinator, worker, reviewer); three
assignable roles (planner, git operator, join verifier); execution tiers
T0–T3; review stringency; work-package graphs; parallel fan-out and join
verification; work-package and review contracts; escalation; opt-in; Spec Kit
CLI bootstrap; Spec Kit consumption rules; rigor profiles L1–L3;
harness-independent capabilities.

Out of scope: specification authoring as a Praxis procedure; automatic Spec
Kit project initialization; automatic agent spawning APIs; model or backend
selection; `/speckit.implement` as executor; issue-tracker products; workflow
dashboards; a general-purpose swarm scheduler; agent-to-agent message buses;
free-form negotiation between workers.

## 3. Design principles

1. Methodology is not the harness and not the model.
2. Roles are explicit, versioned, and bounded. The core four are mandatory.
   Planner, git operator, and join verifier are assignable roles. None of them
   holds acceptance authority.
3. Specification authority is not execution decomposition.
4. Reviewer context is independent of the worker.
5. Evidence over claims.
6. Project-local instructions win unless they explicitly delegate to Praxis.
7. Opt-in is explicit and versioned.
8. Durable facts live in project (or environment) docs. Work packages point.
9. Escalate rather than invent.
10. Rigor is profiled (L1, L2, L3). Orchestration and review stringency scale
    by execution tier (T0–T3).
11. Parallel work is isolated, write-disjoint, and merged serially.
    Integration is verified at the join, not assumed from per-package review.
12. Tier and rigor are selected by risk. They may be raised, never silently
    lowered.

## 4. Capabilities (normative)

The protocol requires these capabilities. Adapters map them to a harness.

| Capability | Meaning |
|---|---|
| Fresh context | A role invocation MUST NOT depend on hidden chat history. Derive state from protocol, project instructions, assignment, and repository. |
| Delegated execution | Coordinator assigns work packages to a worker; does not silently become the worker. |
| Child dispatch | The active harness can launch fresh role children (subagents or equivalent) when the tier requires them. Dispatch may be one level where the harness cannot nest. In that case the operator-facing context MAY act as supervisor and coordinator in one context, recorded in the run; worker, reviewer, planner, git operator, and join verifier remain fresh children. Where the harness cannot dispatch at all, the role stops and reports the limitation. |
| Isolated workspace | Parallel work packages run in isolated working copies, normally one git worktree per package. |
| Independent review | Reviewer MUST NOT continue the worker transcript as authority. |
| Durable evidence | Completion, review, and join verification cite artifacts in the repository or a named evidence path. |
| Serialized merge | Accepted work packages enter a single merge queue owned by one role. |
| Tool access | Workers, reviewers, and verifiers may use the harness shell and tools subject to project rules. |

Cursor and other harnesses are adapters. Paths such as `~/.cursor/skills`
belong in `adapters/cursor/`, not in this protocol.

## 5. Authority model

```text
Operator
   ↓
Supervisor ──→ Planner (on scope or plan revision)
   ↓
Coordinator
   ├── Worker ────────────→ one work package, isolated workspace
   ├── Reviewer ──────────→ independent review, scoped confirmation
   ├── Git operator ──────→ merge queue, branches, pull requests
   ├── Join verifier ─────→ integrated result (T2 and T3)
   └── Planner ───────────→ revised specification or plan
```

The operator is ultimate authority. The supervisor owns implementation
direction across packages and issue of the coordinator instruction. The
coordinator owns the work-package graph, the worker and reviewer loop, and
correction. The reviewer reports to the coordinator. The git operator merges
only work the coordinator has accepted and holds no acceptance authority. The
join verifier is read-only and reports to the coordinator. The planner
produces revised specification and plan artifacts and holds no execution or
acceptance authority.

Worker and reviewer MUST remain separate contexts at every tier that uses
them. On T1 only, the operator MAY allow supervisor and coordinator in one
context. On T2 and T3, supervisor and coordinator are separate contexts when a
coordinator is active, unless the harness cannot nest dispatch (§4); that
allowance is recorded in the run.

## 6. Role contracts

### 6.1 Supervisor

Maintain implementation-level direction. Consume an approved specification,
a run record from `praxis-run`, and, if present, Spec Kit artifacts. Issue a
self-contained instruction to a fresh coordinator for each major work package.
Optional read-only consistency preflight (for example Spec Kit analyze
output). Invoke the planner when direction depends on a revised specification
or plan and the operator has authorized that revision.

SHALL NOT: routine implementation; replace the reviewer; silently change
specification or architecture; invoke `/speckit.implement`.

Instruction MUST include: objective, execution tier and its rationale, rigor
profile, constraints, prior decisions, desired outcome, permitted scope,
exclusions, escalation points, and the review stringency that follows from
the tier.

### 6.2 Coordinator

Inspect repository state. Convert supervisor direction into bounded work
packages and, for T2 and T3, an explicit work-package graph: dependencies,
write sets, parallelism note, merge order, and join checks. Combine, split,
or reorder Spec Kit `tasks.md` items; add validation; do not expand
specification scope.

Select the tier when the supervisor did not, using §8. A coordinator may
raise the tier or rigor; it MUST NOT silently lower either.

Commission one independent reviewer per work package. Own correction loops
within the tier cycle budget (§8). After a revision, commission a fresh
reviewer for scoped confirmation or a full re-review according to the
confirmation-scope rule. Invoke the planner through the supervisor when
discoveries invalidate the specification or plan. Request a git-operator
merge for each accepted work package. For T2 and T3, commission the join
verifier on the integrated result before closing.

`correct-course`: stop affected work packages, re-scope within authorized
limits, invoke the planner through the supervisor when the plan must change,
or escalate.

SHALL NOT: treat worker self-assessment as review; waive acceptance criteria;
use reviewer prose as a patch without a worker assignment; treat `tasks.md`
as worker assignments; launch workers whose write sets overlap; verify its own
merge; merge work itself when a git operator is available.

### 6.3 Worker

Execute one work package in the workspace named by the assignment. Read the
assignment and project instructions. Remain in scope and within the permitted
write set. Run required sensors. Return a completion or blocker report.

Workers MUST NOT commit, push, alter branch history, or merge unless the
assignment explicitly grants that authority. Workers MUST NOT launch other
roles or message other workers. Prefer the isolated worktree the assignment
names; if it is missing, stop and report rather than editing a shared tree.

SHALL NOT declare completion without the listed evidence
(verification-before-completion) or assume reviewer authority. SHALL NOT
invoke `/speckit.implement`.

### 6.4 Reviewer

Independent context. Reconstruct from assignment and repository.

Review depth follows the tier and the rigor profile:

* Single combined pass: assignment and specification compliance plus quality
  appropriate to the rigor profile. Permitted on T1 and L1.
* Two-phase: Phase A (assignment and specification compliance: missing,
  extra, scope) then Phase B (quality and safety appropriate to the profile).
  Required on T2 and T3 and on L2 and L3.

Decisions:

* `ACCEPT`
* `ACCEPT WITH NON-BLOCKING FINDINGS`
* `REJECT / CORRECTION REQUIRED`
* `BLOCKED / INSUFFICIENT EVIDENCE`

Scoped-confirmation decisions, used after a revision:

* `CONFIRM` — every prior finding ID is closed with cited evidence and the
  fix introduced no new `BLOCKER` or `MAJOR` finding.
* `FIX_AGAIN` — an actionable finding remains within the cycle budget.
* `BLOCKED` — evidence is insufficient, the fix needs redesign, or a
  requirement exceeds current authority.

A revision is confirmed scoped by default. A full re-review is required when
the fix changes a public interface, schema, or design decision, or when the
fix introduces a new `BLOCKER` or `MAJOR` finding. A confirmation MUST account
for every prior finding ID and MUST NOT re-litigate settled dispositions.

Immutability gate. Before review the coordinator records a fingerprint of the
reviewed revision and review surface (revision plus a hash of the assignment,
worker return, and changed paths). After review it compares the fingerprint. A
reviewer-caused mutation invalidates the review and blocks adoption pending
investigation. Only the designated return path outside the reviewed surface
may change.

SHALL NOT: silently repair the worker; modify acceptance criteria; expand the
package; approve from worker assertions alone; re-run a full review when a
scoped confirmation applies.

### 6.5 Planner (assignable)

Invoked by the supervisor or the coordinator when a discovery invalidates the
specification, plan, or task decomposition, or when the objective is
under-specified enough that decomposition would invent scope.

Read the authoritative sources and the repository. Produce revised
specification, plan, or task artifacts and a change summary stating what
changed, why, the authoritative basis, and what remains unresolved. Stay
within the scope the supervisor authorized. When a needed change exceeds that
scope, stop and return an escalation instead of writing it.

SHALL NOT: implement product changes; assign work packages; review; change
acceptance criteria outside the authorized scope; invent authoritative data.

### 6.6 Git operator (assignable)

Own repository landing mechanics for accepted work: branch and worktree
creation or cleanup when asked, commit preparation, pull-request creation,
CI status triage, and the serial merge queue.

Act only on work the coordinator has accepted and named. Merge in the
dependency order the coordinator recorded. Report merge conflicts, failing
gates, or a stale base branch to the coordinator instead of resolving product
conflicts by rewriting either side.

SHALL NOT: change product code to make a merge pass; decide acceptance;
force-push; rewrite published history; bypass hooks or required checks; merge
unaccepted or unjoined work.

### 6.7 Join verifier (assignable)

Read-only verification of the integrated result on T2 and T3. Reconstruct
from the specification, the work-package graph, the recorded merge order, and
the actual integrated tree.

Verify that accepted work packages compose: shared invariants, cross-package
contracts, generated artifacts, migrations, and the cross-cutting sensors the
coordinator named. Per-package review is not evidence about the join.

Decisions:

* `INTEGRATED` — every named join check passes on the integrated tree.
* `FIX_REQUIRED` — a join defect is actionable within the remaining cycle
  budget.
* `BLOCKED` — the integrated result cannot be verified with available
  evidence or authority.

SHALL NOT: repair the tree; re-review settled per-package findings without a
join consequence; approve from per-package verdicts alone. The same
immutability gate as review (§6.4) applies: the coordinator records the
integrated revision fingerprint before and after join verification, and a
verifier-caused mutation invalidates the result.

## 7. Work-package contract

Durable documents (constitution, development-context entry, decisions, project
AGENTS.md) are referenced, not pasted, unless the profile requires a revision
pin.

Every worker assignment MUST identify:

* objective
* authoritative inputs (paths and precedence)
* allowed scope and non-goals
* likely files or components (hints unless stated as a lock)
* permitted write paths, stated as paths or globs
* dependencies (other work packages, by id)
* invariants
* validation and sensors (commands and pass/fail rule)
* evidence required
* completion criteria
* rigor profile (L1, L2, or L3)
* execution tier (T0, T1, T2, or T3)
* review stringency (review depth, cycle budget, confirmation scope, join
  verification)
* workspace: isolated worktree and branch name, or the shared-tree exception
* parallel note: parallel-safe, or must-serialize with ordering
* allowed discretion
* escalation conditions
* git authority: none unless explicitly granted
* join checks (T2 and T3)

Worker return MUST include: what changed; files; sensors and results;
limitations; deviations; blockers; revision identifier; evidence pointers.

Representation is not prescribed. A markdown template is in
`examples/work-package-template.md`.

## 8. Execution tiers and review stringency

### 8.1 Tiers

| Tier | Typical work | Roles | Review | Cycle budget | Evidence |
|---|---|---|---|---|---|
| T0 direct | One small reversible edit, low risk | None (operator-facing agent acts directly) | Self-check only; no independent review | 0 | Diff plus named checks |
| T1 package | One bounded work package, low or medium risk | Worker, reviewer | Combined pass on L1; two-phase on L2 or above; scoped confirmation after fixes | 2 | Tests or equivalent sensors; command output |
| T2 program | Two or more dependency-ready, write-disjoint work packages | Coordinator, workers, reviewers, git operator, join verifier; planner on demand | Two-phase review per package; scoped confirmation; join verification | 2 | Sensors plus integration evidence |
| T3 high rigor | Scientific/HPC, safety, production data, or irreproducible-if-wrong work | T2 roles, plus provenance and mandatory join verification | Two-phase review with provenance; scoped confirmation; join verification | 3 | Provenance (inputs, versions, commands, artifacts); bounded claims if incomplete |

T0 criteria: the change is small, localized, easily reversible, and carries
no shared interface, schema, migration, production, safety, or data effect.
Any failed criterion puts the work at T1 or above. When tier selection is
uncertain between T1 and T2, choose T1 and raise the tier if a second
independent work package appears. Raising a tier mid-run is permitted and
recorded; lowering it requires the operator.

### 8.2 Rigor profiles

| Profile | Typical work | Evidence | Reviewer |
|---|---|---|---|
| L1 | Docs, low-risk config under project rules | Diff plus named checks | Combined pass allowed |
| L2 | Application/automation with tests | Tests or equivalent sensors; command output | Two-phase |
| L3 | Scientific/HPC, safety, irreproducible-if-wrong | Provenance (inputs, versions, commands, artifacts); bounded claims if incomplete | Two-phase; `BLOCKED` if required provenance is missing |

Mapping: T0 uses no rigor profile. T1 uses L1 or L2. T2 uses L2, or L3 when
the work requires provenance. T3 requires L3. A project AGENTS.md MAY set a
default rigor. A role MAY raise rigor; it MUST NOT silently lower it.

### 8.3 Review stringency fields

Each work package records:

* **Review depth:** `single_pass`, `two_phase`, or `two_phase_join`.
  `two_phase_join` requires the join verifier.
* **Cycle budget:** number of `REJECT / CORRECTION REQUIRED` and `FIX_AGAIN`
  cycles permitted on the package: 2 for T1 and T2, 3 for T3, 0 for T0.
  After the budget is exhausted the coordinator escalates. It MUST NOT start
  another cycle or relabel an exhausted run as accepted.
* **Confirmation scope:** `scoped` by default after a revision. `full` when
  the fix changes a public interface, schema, or design decision, or when a
  new `BLOCKER` or `MAJOR` finding appears.
* **Join verification:** required for T2 and T3; not used on T1.

## 9. Lifecycle

```text
Optional Spec Kit front end → Supervisor → (T0: direct, no delegation)
Existing specification        → Supervisor
        ↓
praxis-run tier selection (T0–T3) → Supervisor instruction
        ↓
Coordinator → work-package graph
        ↓
ready, write-disjoint work packages → workers in isolated worktrees (parallel)
        ↓
one independent reviewer per package (parallel)
        ↓
ACCEPT / ACCEPT WITH NON-BLOCKING FINDINGS
        ↓
git operator serial merge queue (dependency order)
        ↓
T2/T3: join verifier on the integrated tree
        ↓
INTEGRATED → close
FIX_REQUIRED / REJECT → correction within budget → reviewer or join re-check
BLOCKED, merge conflict, or budget exceeded → escalate
correct-course → planner (through supervisor) if the specification or plan changed
```

Per-package legs (worker, revision) are sequential within a package. Separate
packages may run concurrently only under §10.

## 10. Parallel work rules

1. Validate the dependency graph before dispatch. A work package is ready only
   when every dependency is accepted.
2. Fan out only ready packages whose permitted write sets are disjoint. One
   path or glob MUST have one owner.
3. Give each parallel worker its own workspace, normally one git worktree on
   its own branch. No shared working tree, no cross-worker messaging.
4. Treat shared files, generated artifacts, lockfiles, migrations, and
   cross-cutting tests as must-serialize; record their ordering.
5. Serialize acceptance and merge. The coordinator accepts each package after
   its reviewer; the git operator merges accepted packages one at a time in
   dependency order.
6. Verify the join on T2 and T3 before closing. Per-package `ACCEPT` does not
   prove that independently accepted packages compose.
7. If parallel packages need to coordinate to proceed, stop fanning out:
   merge them into one package or serialize them.
8. If in-flight discovery changes a shared contract, stop the affected
   packages, invoke the planner when the specification or plan is invalidated,
   and re-plan before dispatching more work.
9. Record the reviewer and join-verifier immutability checks (pre and post
   fingerprints) in the run evidence. A mismatch blocks adoption.

## 11. Escalation

Escalate on: conflicting requirements; required scope expansion; architecture
outside authority; unauthorized destructive or irreversible operations;
failed or impossible validation; missing authoritative data; security-sensitive
change without authorization; project instructions conflicting with the
assignment; merge conflict or integration failure; a mid-run write-set
collision; an exhausted cycle budget.

Path: Worker/Reviewer/Join verifier → Coordinator → Supervisor → Operator.

## 12. Opt-in

Activation requires a project-local marker. Recommended: repository-root
`AGENTS.md`.

Sufficient marker:

```text
adopts the praxis hierarchical implementation workflow v0.5
```

Also accepted:

```text
adopts the hierarchical implementation workflow v0.5
adopts the praxis hierarchical implementation workflow v0.4
adopts the hierarchical implementation workflow v0.4
adopts the praxis hierarchical implementation workflow v0.3
adopts the hierarchical implementation workflow v0.3
adopts the praxis hierarchical implementation workflow v0.2
adopts the hierarchical implementation workflow v0.2
```

A project that pins a v0.5 checkout activates v0.5 with any accepted marker
above. v0.1 markers and `.specify/` presence do not activate Praxis.

Search order if root `AGENTS.md` is absent: `.cursor/AGENTS.md`, then
`CLAUDE.md` only if it contains a marker above.

Spec Kit files without a marker do not activate Praxis. Loading a role skill
MUST NOT rewrite project files.

Project-local instructions override this protocol on conflict unless they
delegate to Praxis.

## 13. Invocation gate

1. Find project root.
2. Require an accepted marker (§12). If missing: report inactive; stop; do not
   edit project instructions. Presence of `.specify/` is not a marker.
3. Load project-local instructions.
4. Determine the assignment, execution tier, and rigor. When the operator
   invoked `praxis-run`, use its tier selection; otherwise the supervisor or
   coordinator selects per §8.
5. Inspect the repository (and Spec Kit artifacts if used).
6. Operate in the selected role.

Do not invoke `/speckit.implement`. `/speckit.converge` is not a normative
step. A read-only converge-style gap report MAY be evidence; it is not a
worker assignment until the coordinator issues one.

Optional: Spec Kit `/speckit.analyze` output as supervisor or coordinator
preflight.

## 14. Spec Kit

Project-local Spec Kit use is optional. Mapping:

| Artifact | Treat as |
|---|---|
| constitution | stable principles |
| `spec.md` | feature requirements |
| `plan.md` | intended approach, subject to project authority |
| `tasks.md` | advisory decomposition |
| `[P]` markers in `tasks.md` | scheduling hints for a coordinator, not assignments or a guarantee of write-set disjointness |
| analyze / checklists | supporting preflight; custom checklists are reviewer-owned |

`tasks.md` MUST NOT become worker assignments automatically.

Installing or bootstrapping Praxis MUST NOT create `.specify/` in the current
repository. Opting a project into Praxis MUST NOT initialize Spec Kit.
Initializing Spec Kit MUST NOT opt a project into Praxis. A single
operator-confirmed onboarding operation MAY perform Praxis opt-in, Spec Kit
initialization, or both when each selected option is shown with its effect and
explicitly confirmed. Selecting one option MUST NOT silently perform the other.

Intended front end when Spec Kit is used:

```text
constitution → specify → clarify → plan → tasks → analyze → Supervisor
    → Coordinator → Worker → Reviewer → (Join verifier) → Git operator
```

## 15. Development context vs constitution vs plan

```text
Constitution          stable principles
Development context   current environment facts (project-declared entry)
Feature spec/plan     this objective
```

Example of the split (generic names, not inventory):

| Statement | Authority |
|---|---|
| Persistent services should prefer always-on infrastructure | Constitution |
| A named host is always-on | Development context |
| This component will run on that host | Feature plan |

Do not put volatile inventory in a constitution. Praxis skills MUST NOT embed
host inventory. The project or environment wiki names the context entry.

## 16. Compatibility

Installing Praxis MUST NOT migrate or reinterpret other orchestration
systems. Those projects stay on their local workflow until they opt in.

v0.5 adds an operator-confirmed project onboarding command and clarifies
composite opt-in and Spec Kit initialization without changing the meaning of a
work package, independent review, escalation, or execution tiers.

## 17. Bootstrap and Spec Kit CLI

A valid Praxis installation MUST provide the pinned `specify` CLI. Pin and
install source live in repository `dependencies.lock`. Do not vendor Spec Kit
sources or copy upstream Spec Kit skills into Praxis.

Bootstrap (`scripts/bootstrap.sh`, also `scripts/praxis bootstrap`):

1. Validate this Praxis tree.
2. Check whether `specify` is installed.
3. Compare the installed version to the pin.
4. Install the pinned release if `specify` is missing.
5. Fail clearly if install or version validation fails.
6. Leave the current project/repository unchanged. Do not create `.specify/`.

Bootstrap is idempotent. It MUST NOT silently replace an incompatible
installed Spec Kit version. An explicit `--replace-pin` flag MAY install the
pinned release over a mismatch.

Successful bootstrap reports the equivalent of:

```text
Praxis: READY
Spec Kit CLI: READY
Project files changed: NO
```

Loading a Praxis role skill MUST NOT run bootstrap and MUST NOT initialize
Spec Kit.

## 18. Explicit Spec Kit project initialization

Project Spec Kit state is created only by an explicit operation
(`scripts/speckit-init.sh --integration <name>`, also
`scripts/praxis speckit-init --integration <name>`) on the current target
repository.

Spec Kit initialization requires an explicit harness integration selected by the
operator:

```text
specify init --here --integration <name> --non-interactive --force --ignore-agent-tools
```

Praxis does not choose a default harness integration. `scripts/speckit-init.sh`
(and `praxis speckit-init`) require `--integration <name>` or
`PRAXIS_SPECKIT_INTEGRATION`. `--force` is required by upstream when the
directory is not empty. Praxis still refuses to reinitialize when `.specify/`
already exists, so this is not a destructive overwrite of an existing Spec Kit
project. A second run still verifies `.specify/` and fails if the state is
missing. `--ignore-agent-tools` skips upstream agent-binary checks.

After initialization, the project SHOULD expose the planning skills or commands
that the chosen integration installs for constitution, specify, clarify, plan,
checklist, tasks, and analyze. `/speckit.implement` and `/speckit.converge` MAY
be present as upstream files. They are not the Praxis executor.

Composite onboarding. `scripts/init.sh` (also `scripts/praxis init`) collects
detected project state and operator selections and performs only confirmed
operations: optional git repository initialization and provider remote
creation, Praxis pin, opt-in marker, Spec Kit initialization with an explicit
integration, and optional commit. Interactive mode preselects opt-in and offers
Spec Kit as an explicit toggle that asks for an integration; non-interactive
runs require explicit flags. The command is idempotent and ends with opt-in
status and validation output. Host-specific repository creation is supplied by
a configured local provider command, never embedded in Praxis.

## 19. Version

This document is **v0.5**. The Praxis release version is the repository
`VERSION` file (`0.5.1` for this release). Cite v0.5 in new opt-in markers.
Release tag, `VERSION`, and this protocol minor MUST NOT disagree. Accepted
v0.4, v0.3, and v0.2 markers activate v0.5 when the project pins a v0.5
checkout.
