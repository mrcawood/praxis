---
name: praxis-worker-role
description: Invoke Praxis worker for hierarchical implementation workflow v0.5. Execute one work package in its assigned workspace.
agent: praxis-worker
triggers:
  - user
---

Invoke the Praxis worker subagent to execute one work package in its assigned workspace.

Use when the project adopts praxis v0.5, v0.4, v0.3, or a compatible v0.2 marker.

The worker will:
- Implement only the assigned package in its worktree
- Run listed sensors and record pass or fail
- Return completion or blocker report with evidence

Do not use for review tasks or expanding scope beyond the assignment.
