---
name: praxis-worker-role
description: Invoke Praxis worker for hierarchical implementation workflow v0.5. Execute one work package in its assigned workspace.
metadata:
  workflow: praxis-hierarchical-implementation-v0.5
  role: worker
---

Delegation entry point for the Praxis worker role.

Use when the project adopts praxis v0.5, v0.4, v0.3, or a compatible v0.2 marker.

Delegate the task to the `praxis-worker` subagent (via the Task tool or an
`@praxis-worker` mention). Do not perform the worker role in this context;
subagents run in a fresh child session, which the role requires.

The worker will:
- Implement only the assigned package in its worktree
- Run listed sensors and record pass or fail
- Return completion or blocker report with evidence

Do not use for review tasks or expanding scope beyond the assignment.
