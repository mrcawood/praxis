---
name: praxis-planner-role
description: Invoke Praxis planner for hierarchical implementation workflow v0.5. Revise a specification or plan invalidated by a discovery.
metadata:
  workflow: praxis-hierarchical-implementation-v0.5
  role: planner
---

Delegation entry point for the Praxis planner role.

Use when the project adopts praxis v0.5, v0.4, v0.3, or a compatible v0.2 marker.

Delegate the task to the `praxis-planner` subagent (via the Task tool or an
`@praxis-planner` mention). Do not perform the planner role in this context;
subagents run in a fresh child session, which the role requires.

The planner will:
- Revise only the named specification or plan artifacts
- Cite the authoritative basis and list affected packages
- Escalate when a change exceeds the authorized scope

Do not use for implementation or review tasks.
