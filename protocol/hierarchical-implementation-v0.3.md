# Praxis — Hierarchical Implementation Workflow v0.3

Normative protocol. This repository contains no project-specific state and no
private infrastructure inventory. Reconstruct active work from the target
project.

The released v0.2 protocol remains in `hierarchical-implementation-v0.2.md`.
v0.3 adds install-time Spec Kit CLI availability. It does not change the
four-role authority model.

Changes to role authority or lifecycle semantics SHOULD bump the protocol
version.

## 1. Purpose

Translate an approved implementation objective into bounded work. Delegate
implementation without losing project-level control. Review completed work
independently. Manage correction loops. Preserve an authority hierarchy.
Operate across fresh agent contexts and more than one coding harness.

Praxis does not define project initialization, specification authoring, or
domain methodology. A valid Praxis installation MUST make the pinned Spec Kit
CLI available (§16). Creating Spec Kit project state (`.specify/`) remains
optional and explicit (§17). An optional Spec Kit front end MAY enrich the
contract the supervisor consumes. The path Existing specification →
Supervisor does not require `.specify/`.

## 2. Scope

In scope: four roles (supervisor, coordinator, worker, reviewer); work-package
and review contracts; escalation; opt-in; Spec Kit CLI bootstrap; Spec Kit
consumption rules; rigor profiles; harness-independent capabilities.

Out of scope: specification authoring as a Praxis procedure; automatic Spec
Kit project initialization; automatic agent spawning APIs; model/backend
selection; `/speckit.implement` as executor; issue-tracker products; workflow
dashboards.

## 3. Design principles

1. Methodology is not the harness and not the model.
2. Four execution roles. No extra orchestration roles.
3. Specification authority is not execution decomposition.
4. Reviewer context is independent of the worker.
5. Evidence over claims.
6. Project-local instructions win unless they explicitly delegate to Praxis.
7. Opt-in is explicit and versioned.
8. Durable facts live in project (or environment) docs. Work packages point.
9. Escalate rather than invent.
10. Rigor is profiled (L1, L2, L3).

## 4. Capabilities (normative)

The protocol requires these capabilities. Adapters map them to a harness.

| Capability | Meaning |
|---|---|
| Fresh context | A role invocation MUST NOT depend on hidden chat history. Derive state from protocol, project instructions, assignment, and repository. |
| Delegated execution | Coordinator assigns work packages to a worker; does not silently become the worker. |
| Isolated workspace | Prefer an isolated working copy when the project or operator requires it (for example a git worktree). |
| Tool access | Worker and reviewer may use the harness shell/tools subject to project rules. |
| Independent review | Reviewer MUST NOT continue the worker transcript as authority. |
| Evidence capture | Completion and review cite artifacts in the repository or specified logs. |

Cursor, OpenHands, and others are adapters. Paths such as `~/.cursor/skills`
belong in `adapters/cursor/`, not in this protocol.

## 5. Authority model

```text
Operator
   ↓
Supervisor
   ↓
Coordinator
        ├── Worker
        └── Reviewer
```

The operator is ultimate authority. The supervisor owns implementation
direction across packages. The coordinator owns the worker/reviewer loop.
The reviewer reports to the coordinator.

On rigor L1 only, operator MAY allow supervisor and coordinator in one
context. Worker and reviewer MUST remain separate contexts at every rigor
level. On L2 and L3, supervisor and coordinator are separate contexts when
a coordinator is active.

## 6. Role contracts

### 6.1 Supervisor

Maintain implementation-level direction. Consume approved specification and,
if present, Spec Kit artifacts. Issue a self-contained instruction to a fresh
coordinator. Optional read-only consistency preflight (for example Spec Kit
analyze output).

SHALL NOT: routine implementation; replace the reviewer; silently change
specification or architecture; invoke `/speckit.implement`.

Instruction MUST include: objective, constraints, prior decisions, desired
outcome, permitted scope, exclusions, escalation points, default rigor
profile if the project did not set one.

### 6.2 Coordinator

Inspect repository state. Convert supervisor direction into bounded work
packages. Optional readiness gate before the first worker. Combine, split, or
reorder Spec Kit `tasks.md` items; add validation; do not expand spec scope.
Commission independent review. Own correction loops with a bound of **3**
`REJECT / CORRECTION REQUIRED` cycles on the same package, then escalate.

`correct-course`: stop the package, re-scope within authorized limits, or
escalate when discoveries invalidate the plan.

SHALL NOT: treat worker self-assessment as review; waive acceptance criteria;
use reviewer prose as a patch without a worker assignment; treat `tasks.md`
as worker assignments.

### 6.3 Worker

Execute one work package. Read the assignment and project instructions.
Remain in scope. Run required sensors. SHALL NOT declare completion without
the listed evidence (verification-before-completion). Return a completion or
blocker report. SHALL NOT invoke `/speckit.implement` or assume reviewer
authority.

### 6.4 Reviewer

Independent context. Reconstruct from assignment and repository.

* L2 and L3: Phase A (assignment/spec compliance: missing, extra, scope)
  then Phase B (quality/safety appropriate to the profile).
* L1: one combined pass is allowed.

Decisions:

* `ACCEPT`
* `ACCEPT WITH NON-BLOCKING FINDINGS`
* `REJECT / CORRECTION REQUIRED`
* `BLOCKED / INSUFFICIENT EVIDENCE`

SHALL NOT: silently repair the worker; modify acceptance criteria; expand the
package; approve from worker assertions alone.

## 7. Work-package contract

Durable documents (constitution, development-context entry, decisions, project
AGENTS.md) are referenced, not pasted, unless the profile requires a revision
pin.

Every worker assignment MUST identify:

* objective
* authoritative inputs (paths and precedence)
* allowed scope and non-goals
* likely files or components (hints unless stated as a lock)
* dependencies
* invariants
* validation / sensors (commands and pass/fail rule)
* evidence required
* completion criteria
* rigor profile (L1, L2, or L3)
* allowed discretion
* escalation conditions
* parallel note (isolated vs must-serialize)

Worker return MUST include: what changed; files; sensors and results;
limitations; deviations; blockers; revision identifier; evidence pointers.

Representation is not prescribed. A markdown template is in
`examples/work-package-template.md`.

## 8. Rigor profiles

| Profile | Typical work | Evidence | Reviewer |
|---|---|---|---|
| L1 | Docs, low-risk config under project rules | Diff plus named checks | Combined pass allowed |
| L2 | Application/automation with tests | Tests or equivalent sensors; command output | Phase A then B |
| L3 | Scientific/HPC, safety, irreproducible-if-wrong | Provenance (inputs, versions, commands, artifacts); bounded claims if incomplete | Phase A then B; BLOCKED if evidence missing |

Project AGENTS.md SHOULD set a default. If unset, the coordinator picks using
project class (documentation L1, application L2, scientific/HPC L3) and MAY
raise, never silently lower.

## 9. Lifecycle

```text
Optional Spec Kit front end → Supervisor
Existing specification        → Supervisor
        ↓
Coordinator (optional readiness gate)
        ↓
Work package → Worker → Reviewer
        ↓
ACCEPT / ACCEPT WITH NON-BLOCKING FINDINGS → close
REJECT → correction (max 3) → Worker → Reviewer
BLOCKED or bound exceeded → escalate
correct-course → Supervisor if spec/architecture
```

## 10. Escalation

Escalate on: conflicting requirements; required scope expansion; architecture
outside authority; unauthorized destructive or irreversible operations;
failed or impossible validation; missing authoritative data; security-sensitive
change without authorization; project instructions conflicting with the
assignment.

Path: Worker/Reviewer → Coordinator → Supervisor → Operator.

## 11. Opt-in

Activation requires a project-local marker. Recommended: repository-root
`AGENTS.md`.

Sufficient marker:

```text
adopts the praxis hierarchical implementation workflow v0.3
```

Also accepted:

```text
adopts the hierarchical implementation workflow v0.3
```

v0.2 markers also activate this protocol (same four roles and gates).

Sufficient v0.2 marker:

```text
adopts the praxis hierarchical implementation workflow v0.2
```

Also accepted:

```text
adopts the hierarchical implementation workflow v0.2
```

v0.1 legacy workflow markers do **not** activate v0.3.

Search order if root `AGENTS.md` is absent: `.cursor/AGENTS.md`, then
`CLAUDE.md` only if it contains a marker above.

Spec Kit files without a marker do not activate Praxis. Loading a role skill
MUST NOT rewrite project files.

Project-local instructions override this protocol on conflict unless they
delegate to Praxis.

## 12. Invocation gate

1. Find project root.
2. Require a v0.3 or v0.2 marker (§11). If missing: report inactive; stop;
   do not edit project instructions. Presence of `.specify/` is not a marker.
3. Load project-local instructions.
4. Determine assignment and rigor.
5. Inspect repository (and Spec Kit artifacts if used).
6. Operate in the selected role.

Do not invoke `/speckit.implement`. `/speckit.converge` is not a normative
step. A read-only converge-style gap report MAY be evidence; it is not a
worker assignment until the coordinator issues one.

Optional: Spec Kit `/speckit.analyze` output as supervisor/coordinator
preflight.

## 13. Spec Kit

Project-local Spec Kit use is optional. Mapping:

| Artifact | Treat as |
|---|---|
| constitution | stable principles |
| `spec.md` | feature requirements |
| `plan.md` | intended approach, subject to project authority |
| `tasks.md` | advisory decomposition |
| analyze / checklists | supporting preflight; custom checklists are reviewer-owned |

`tasks.md` MUST NOT become worker assignments automatically.

Installing or bootstrapping Praxis MUST NOT create `.specify/` in the current
repository. Opting a project into Praxis MUST NOT initialize Spec Kit.
Initializing Spec Kit MUST NOT opt a project into Praxis.

Intended front end when Spec Kit is used:

```text
constitution → specify → clarify → plan → tasks → analyze → Supervisor
    → Coordinator → Worker → Reviewer
```

## 14. Development context vs constitution vs plan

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

Do not put volatile inventory in a constitution. Praxis skills MUST NOT
embed host inventory. The project or environment wiki names the context
entry (an environment may use a wiki `AGENT_CONTEXT.md`; that path is not
part of this protocol).

## 15. Compatibility

Installing Praxis MUST NOT migrate or reinterpret other orchestration
systems. Those projects stay on their local workflow until they opt in.

## 16. Bootstrap and Spec Kit CLI

A valid Praxis installation MUST provide the pinned `specify` CLI. Pin and
install source live in repository `dependencies.lock`. Do not vendor Spec
Kit sources or copy upstream Spec Kit skills into Praxis.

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

## 17. Explicit Spec Kit project initialization

Project Spec Kit state is created only by an explicit operation
(`scripts/speckit-init.sh`, also `scripts/praxis speckit-init`) on the
current target repository.

The supported Cursor integration command (Spec Kit v1.0.1) is:

```text
specify init --here --integration cursor-agent --non-interactive --force --ignore-agent-tools
```

`--force` is required by upstream when the directory is not empty. Praxis
still refuses to reinitialize when `.specify/` already exists, so this is
not a destructive overwrite of an existing Spec Kit project. A second run
still verifies the Cursor planning skills and fails if they are missing.
`--ignore-agent-tools` skips upstream agent-binary checks. Cursor skills
mode does not require the `cursor-agent` CLI.

After initialization, the project SHOULD expose the Cursor skills (or
equivalent commands) for constitution, specify, clarify, plan, checklist,
tasks, and analyze. `/speckit.implement` and `/speckit.converge` MAY be
present as upstream files. They are not the Praxis executor.

## 18. Version

This document is **v0.3**. The Praxis release version is the repository
`VERSION` file (`0.3.0` for this release). Cite v0.3 in new opt-in markers.
Release tag, `VERSION`, and this protocol minor MUST NOT disagree.
