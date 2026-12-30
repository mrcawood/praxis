# Work package template

Coordinator fills this for one worker. Paths are project-relative.

## Objective

## Authoritative inputs

Precedence and paths (constitution, development-context entry, spec, plan,
decisions). Prefer pointers over paste.

## Allowed scope

## Non-goals

## Likely files or components

Hints unless stated as a lock.

## Permitted write paths

Paths or globs. One owner per path.

## Dependencies

Other work packages by id.

## Workspace

Isolated worktree and branch name, or the recorded shared-tree exception.

## Invariants

## Validation / sensors

Commands and pass/fail rule.

## Evidence required

## Completion criteria

## Execution tier

T0 / T1 / T2 / T3, with the tier rationale.

## Rigor profile

L1 / L2 / L3

## Review stringency

- Review depth: `single_pass` / `two_phase` / `two_phase_join`
- Cycle budget: number permitted by tier (2 for T1 and T2, 3 for T3)
- Confirmation scope: `scoped` (default) or `full`
- Join verification: required on T2 and T3

## Allowed discretion

## Escalation conditions

## Git authority

None unless explicitly granted.

## Parallel note

Parallel-safe, or must-serialize with ordering.

## Join checks

T2 and T3 only: shared invariants, cross-package contracts, and cross-cutting
sensors the join verifier must run on the integrated tree.
