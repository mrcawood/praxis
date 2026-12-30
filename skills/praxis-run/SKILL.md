---
name: praxis-run
description: >-
  Entry point for Praxis hierarchical implementation workflow v0.5. Use when
  the operator says "praxis run" or asks to implementation-run an objective
  under Praxis. Selects execution tier T0 to T3, rigor, and review
  stringency, then acts directly at T0 or hands to the supervisor.
---

# Praxis run

The one entry point. Use when the project opts into a v0.5, v0.4, v0.3, or v0.2
praxis marker and the operator asks to implement an objective, feature, or
fix under Praxis.

This skill selects behavior. It does not replace the role skills; T1 to T3
hand to `praxis-supervisor`.

## Gate

1. Find the project root.
2. Require a v0.5, v0.4, v0.3, or v0.2 opt-in marker in project `AGENTS.md` (or the
   protocol fallback). If missing: report inactive and stop. `.specify/` is
   not a marker.
3. Load project-local instructions. They win on conflict.
4. Read the objective, any approved specification or Spec Kit artifacts, and
   inspect the repository state.
5. If the project has no approved specification and the objective is
   non-trivial, do not invent one. Either the operator supplies it, or the
   supervisor invokes `praxis-planner` within authorized scope.

Do not run Praxis bootstrap. Do not initialize Spec Kit.

## Select the tier

Classify the work, then record the tier, rigor, review stringency, and one
sentence of rationale in the run output and in the supervisor instruction.

| Tier | Select when | Behavior |
|---|---|---|
| T0 direct | One small, localized, reversible change; no shared interface, schema, migration, production, safety, or data effect | Act directly under project rules. Run named checks. No delegation, no independent review |
| T1 package | One bounded work package, low or medium risk, single workspace | Worker, then independent reviewer at the rigor's review depth, scoped confirmation after fixes, up to 2 cycles |
| T2 program | Two or more dependency-ready, write-disjoint work packages, or a multi-component objective | Coordinator with work-package graph, parallel workers in isolated worktrees, reviewer per package, git operator serial merge queue, join verifier, up to 2 cycles |
| T3 high rigor | Scientific/HPC, safety, production data, or irreproducible-if-wrong work | T2 plus provenance, L3 rigor, mandatory join verification, up to 3 cycles |

Selection rules:

- When uncertain between T1 and T2, choose T1. Raise the tier if a second
  independent work package appears; a raise is recorded and does not restart
  the run.
- Lowering a tier or rigor requires the operator.
- Rigor: use the project default when set. Otherwise docs or low-risk config
  are L1, application or automation with tests are L2, scientific/HPC,
  safety, or irreproducible work is L3. T3 requires L3. Raise when in doubt;
  never silently lower.
- Review stringency follows the tier: review depth `single_pass` for T1/L1,
  `two_phase` for L2 or above, `two_phase_join` for T2 and T3. Confirmation
  scope is `scoped` by default; `full` when a fix changes a public interface,
  schema, or design, or introduces a new `BLOCKER` or `MAJOR`.

## Execute

- T0: perform the change within project rules. Run the named checks, report
  changed paths, commands, and results. If any T0 criterion fails, stop and
  reclassify to T1 or above.
- T1, T2, T3: load `praxis-supervisor` and follow it. Put the objective,
  tier and rationale, rigor, review stringency, constraints, and validation
  into the supervisor instruction. Do not implement or review as the
  supervisor.

## Output

Tier, rigor, review stringency, and rationale; then either the T0 change
report or the supervisor and coordinator results. State which claims are
parent-verified and which rest on child reports.
