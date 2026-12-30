---
name: praxis-coordinator-role
description: Invoke Praxis coordinator for hierarchical implementation workflow v0.5. Own the work-package graph, workers, reviewers, and merge order.
agent: praxis-coordinator
triggers:
  - user
---

Invoke the Praxis coordinator subagent to own the work-package graph, workers, reviewers, and merge order.

Use when the project adopts praxis v0.5, v0.4, v0.3, or a compatible v0.2 marker.

The coordinator will:
- Build the work-package graph and dispatch ready write-disjoint workers
- Commission a fresh reviewer per package and own correction
- Request the git operator and the join verifier on T2 and T3

Do not use for implementation or review tasks.
