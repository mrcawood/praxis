---
name: praxis-join-verifier-role
description: Invoke Praxis join-verifier for hierarchical implementation workflow v0.5. Verify the integrated result on T2 and T3.
metadata:
  workflow: praxis-hierarchical-implementation-v0.5
  role: join-verifier
---

Delegation entry point for the Praxis join-verifier role.

Use when the project adopts praxis v0.5, v0.4, v0.3, or a compatible v0.2 marker.

Delegate the task to the `praxis-join-verifier` subagent (via the Task tool or an
`@praxis-join-verifier` mention). Do not perform the join-verifier role in this context;
subagents run in a fresh child session, which the role requires.

The join-verifier will:
- Run the named join checks on the integrated tree
- Account for every check with evidence
- Return INTEGRATED, FIX_REQUIRED, or BLOCKED

Do not use for implementation or per-package review.
