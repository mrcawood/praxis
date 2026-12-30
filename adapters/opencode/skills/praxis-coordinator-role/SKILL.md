---
name: praxis-coordinator-role
description: Invoke Praxis coordinator for hierarchical implementation workflow v0.5. Own the work-package graph, workers, reviewers, and merge order.
metadata:
  workflow: praxis-hierarchical-implementation-v0.5
  role: coordinator
---

Delegation entry point for the Praxis coordinator role.

Use when the project adopts praxis v0.5, v0.4, v0.3, or a compatible v0.2 marker.

Delegate the task to the `praxis-coordinator` subagent (via the Task tool or an
`@praxis-coordinator` mention). Do not perform the coordinator role in this context;
subagents run in a fresh child session, which the role requires.

The coordinator will:
- Build the work-package graph and dispatch ready write-disjoint workers
- Commission a fresh reviewer per package and own correction
- Request the git operator and the join verifier on T2 and T3

Do not use for implementation or review tasks.
