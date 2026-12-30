---
name: praxis-supervisor-role
description: Invoke Praxis supervisor for hierarchical implementation workflow v0.5. Issue a self-contained coordinator instruction for an approved objective.
metadata:
  workflow: praxis-hierarchical-implementation-v0.5
  role: supervisor
---

Delegation entry point for the Praxis supervisor role.

Use when the project adopts praxis v0.5, v0.4, v0.3, or a compatible v0.2 marker.

Delegate the task to the `praxis-supervisor` subagent (via the Task tool or an
`@praxis-supervisor` mention). Do not perform the supervisor role in this context;
subagents run in a fresh child session, which the role requires.

The supervisor will:
- Consume an approved spec or run record
- Issue one coordinator instruction with tier and rigor
- Invoke the planner when scope or plan revision is authorized

Do not use for implementation or review tasks.
