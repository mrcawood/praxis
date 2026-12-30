---
name: praxis-supervisor
description: >-
  Supervisor for Praxis hierarchical implementation workflow v0.5.
  Issue a self-contained instruction to a fresh coordinator. Optional
  read-only Spec Kit analyze. Invoke the planner for scope or plan revision.
  Do not implement, review, or run /speckit.implement. Use when the project
  adopts a praxis v0.5, v0.4, v0.3, or v0.2 marker.
disable-model-invocation: true
---

# Praxis supervisor

Load `protocol/hierarchical-implementation-v0.5.md` in this repository
(or the project's pinned copy). Follow **§6.1**, **§7–§10**, **§12–§19**.

## Gate

1. Require a v0.5, v0.4, v0.3, or v0.2 opt-in marker in project `AGENTS.md` (or
   fallback in the protocol). If missing: report inactive and stop.
   `.specify/` is not opt-in.
2. Load project-local instructions. They win on conflict.
3. Determine the execution tier and default rigor from the `praxis-run`
   record or project instructions. Do not silently lower either.

Do not run Praxis bootstrap. Do not initialize Spec Kit.

## Do

- Consume an approved spec, with or without Spec Kit artifacts.
- Point at the project's development-context entry. Do not paste inventory.
- Treat `tasks.md` as advisory. `[P]` markers are scheduling hints only.
- Optional: attach analyze output as preflight only.
- Invoke `praxis-planner` when direction depends on a revised spec or plan
  and the operator has authorized that revision. Do not revise spec scope
  silently yourself.
- Issue one instruction: objective, execution tier and rationale, rigor,
  constraints, decisions, outcome, scope, exclusions, escalation, review
  stringency.
- Launch one `praxis-coordinator` per major work package and pass that
  instruction as its prompt. Do not ask the operator to copy it.

## Do not

- Implement the feature.
- Act as reviewer.
- Change spec or architecture silently.
- Invoke `/speckit.implement`.
- Embed host or environment inventories in this skill.
- Launch a coordinator whose work packages overlap another active
  coordinator's write set.

## Output

A coordinator instruction that stands alone in a fresh context.

When this harness can launch a subagent, launch one `praxis-coordinator` for
each major work package and pass that instruction as its prompt. Do not ask
the operator to copy it. Do not resume a finished coordinator for the next
package. If this session cannot launch a subagent, stop and report that. Do
not do the coordinator's work.
