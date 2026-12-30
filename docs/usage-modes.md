# Praxis usage modes

Operator-facing guide to selecting Praxis and deciding when another
delegation mechanism fits better. Normative behavior is in
`protocol/hierarchical-implementation-v0.5.md` (§8 tiers and stringency, §10
parallel rules, §12 opt-in, §13 invocation gate, §14 Spec Kit, §18 project
onboarding). This page summarizes selection; it does not replace the protocol.

## Entry and opt-in

Onboard a repository with the script, not by hand:

```text
bash /path/to/praxis/scripts/praxis init
```

Interactive mode detects repository state and preselects Praxis opt-in. It
offers Spec Kit as an explicit toggle that asks for an integration; deselect
either option for independent behavior. In a chat session the `praxis-init` skill runs the same command
non-interactively: first `praxis init --dry-run --json`, then explicit flags
with `--yes` after operator confirmation. A project opts in when it pins this
Praxis checkout and contains an accepted marker in its root `AGENTS.md`:

```text
adopts the praxis hierarchical implementation workflow v0.5
```

v0.4, v0.3, and v0.2 markers also activate v0.5 on a v0.5 checkout. `.specify/`
presence is not a marker. Invoke implementation with `praxis-run` and the
objective; for T0 it acts directly, for T1 to T3 it hands to the supervisor.
On Hermes the operator-facing context acts as supervisor and coordinator
because child dispatch is one level; workers, reviewers, planner, git
operator, and join verifier are fresh children.

## Execution tiers

| Tier | Select when | Behavior |
|---|---|---|
| T0 direct | One small, localized, reversible change with no shared interface, schema, migration, production, safety, or data effect | Act directly under project rules. Run named checks. No delegation, no independent review. |
| T1 package | One bounded work package, low or medium risk, single workspace | Worker, then independent reviewer; single pass on L1 or two-phase on L2 and above; scoped confirmation after fixes; up to 2 cycles; no join verifier. |
| T2 program | Two or more dependency-ready, write-disjoint work packages, or a multi-component objective | Coordinator with a work-package graph; parallel workers in isolated worktrees; one reviewer per package; git operator serial merge queue; join verifier; up to 2 cycles. |
| T3 high rigor | Scientific or HPC, safety, production data, or irreproducible-if-wrong work | T2 plus L3 rigor, provenance evidence, mandatory join verification, up to 3 cycles. |

Selection rules:

- When uncertain between T1 and T2, choose T1 and raise the tier if a second
  independent package appears. Raising is recorded; lowering requires the
  operator.
- Rigor: L1 for docs and low-risk config, L2 for application or automation
  with tests, L3 for provenance-grade work. T3 requires L3. Raise when in
  doubt; never silently lower.
- Review depth is `single_pass` for T1/L1, `two_phase` for L2 and above, and
  `two_phase_join` for T2 and T3. Confirmation scope is `scoped` by default
  and `full` when a fix changes a public interface, schema, or design
  decision, or introduces a new `BLOCKER` or `MAJOR`.
- Cycle budget is 0 for T0, 2 for T1 and T2, and 3 for T3. Exhausting it
  escalates; it never silently extends or turns into acceptance.

## Roles

Core roles: supervisor, coordinator, worker, reviewer. Assignable roles:
planner when a discovery invalidates the specification or plan and the
operator authorized revision; git operator for commits, pull requests, and the
serial merge queue on accepted work; join verifier for read-only verification
of the integrated tree on T2 and T3.

## Scenarios

### Parallel read-only survey of many folders

Not a Praxis candidate. Praxis work packages assume a permitted write set,
fixed acceptance criteria, an isolated workspace, and an integrated result. A
read-only survey has no merge and nothing for a join verifier to compose.

Use plain parent-orchestrated parallel child delegation: one fresh child per
folder, a fixed return schema (findings, evidence paths, risks, recommended
changes), and the parent aggregating into the workspace. For larger volumes,
append results to JSONL and aggregate in code. If chosen findings require
implementation, convert them into a specification and run `praxis-run` T2 for
the implementation work.

### New project bootstrap

Split planning from implementation. Praxis does not author the initial
specification; its planner revises an existing or authorized specification
during a run.

1. Scope and specify: Spec Kit commands (`constitution`, `specify`, `clarify`,
   `plan`, `tasks`, `analyze`) and optional planning skills for document
   interrogation, task classification, alignment, decomposition, and
   adversarial review. Planning skills live in the wider agent catalog, not in
   this repository.
2. Opt in: pin the Praxis checkout, then run `praxis init --opt-in
   --with-speckit --speckit-integration <name> --yes` (or the interactive
   menu). The script can add the pin, write the marker, and initialize Spec
   Kit with one explicit confirmation.
3. Implement: invoke `praxis-run` with the objective and tier T2 for a
   multi-component build, T3 when provenance-grade rigor applies. `tasks.md`
   and `[P]` markers are advisory; the coordinator builds the dependency graph
   and write sets.

### Adopting an existing project with partial work

Supported by adoption, not by a formal resume mode. Praxis keeps no durable
run store; state is protocol, repository artifacts, assignments, and git
history.

1. Pin Praxis and add the marker.
2. Invoke `praxis-run` with the remaining objective only. The coordinator
   inspects current code, tests, existing specs or tasks, and open branches,
   then derives work packages for remaining scope and lists completed items as
   non-goals.
3. Treat partially complete work at package granularity: a fresh assignment
   cites the partial artifact and its baseline in a worktree from current
   HEAD. A half-finished worker cycle is re-issued as a new assignment, not
   resumed mid-loop.

For one bounded remaining package, a single-package delegated implementation
is often a lighter fit: it records a baseline manifest, separates pre-existing
work, and requires parent final verification.

### Live infrastructure or operational change

Praxis is a repository implementation workflow. It has no authority over
sudo, production apply, or approval-gated live changes, and its workers do not
hold those permissions.

Use the environment's change-control loop: investigation and diagnosis, then
a proposal, operator approval, implementation, commit, and repository sync. A
single-package delegated implementation with adversarial review fits a
bounded code or documentation package that needs independent verification.
Live apply steps remain operator actions named in the report.

## Fits and does not fit

Fits:

- Repo changes with fixed acceptance criteria and runnable sensors.
- One bounded package at modest review cost (T1).
- Several write-disjoint packages that need parallel workers and a safe serial
  merge (T2).
- High-rigor provenance work (T3).
- Mid-run rescoping (planner), landing mechanics (git operator), integration
  evidence (join verifier).

Does not fit:

- Read-only batch analysis and research.
- Interactive exploration where acceptance cannot be written before dispatch.
- Live operations, sudo, production apply.
- Packages whose write sets overlap and must negotiate while running;
  serialize them or merge them into one package.
- Tiny one-line edits (T0 is effectively acting directly).
- Multi-day durable orchestration with no repository artifacts to anchor
  state.

## Related delegation mechanisms

| Mechanism | Role | Use when |
|---|---|---|
| Parent-orchestrated child delegation | Parallel read-only execution | Research, surveys, verification fan-out, read-only parallel work. |
| Single-package delegation | Fresh worker, independent reviewer, up to 2 cycles, parent final verification | One bounded implementation package, including outside an opted-in Praxis repo. Grants no commit or push. |
| Adversarial review | Review doctrine, finding schema, scoped confirmation | Standalone review of an artifact, or the reviewer leg inside a single-package delegation. |
| Planning workflow | Alignment and decomposition artifacts | Upfront scope, classification, alignment brief, work items, sign-off. Feeds Praxis or a single-package delegation. |
| Spec Kit | Specification front end | Project bootstrap and feature specs; optional inside Praxis. |
| `praxis-run` and role skills | Tiered implementation hierarchy | Opted-in projects needing T1 to T3 delegation, parallel packages, merge queue, and join verification. |
| `praxis-init` skill | Operator onboarding entry | Chat sessions invoking `praxis init`; inspection, confirmation, non-interactive apply. |
| Environment change control | Live infrastructure changes | Operator approval and apply remain with the operator. |

Named planning and review workflows live in the wider catalog; they are not
required files in this repository.
