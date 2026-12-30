---
name: praxis-supervisor-role
description: Invoke Praxis supervisor for hierarchical implementation workflow v0.5. Issue a self-contained coordinator instruction for an approved objective.
agent: praxis-supervisor
triggers:
  - user
---

Invoke the Praxis supervisor subagent to issue a self-contained coordinator instruction for an approved objective.

Use when the project adopts praxis v0.5, v0.4, v0.3, or a compatible v0.2 marker.

The supervisor will:
- Consume an approved spec or run record
- Issue one coordinator instruction with tier and rigor
- Invoke the planner when scope or plan revision is authorized

Do not use for implementation or review tasks.
