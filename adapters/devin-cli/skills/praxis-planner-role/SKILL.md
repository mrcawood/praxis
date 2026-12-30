---
name: praxis-planner-role
description: Invoke Praxis planner for hierarchical implementation workflow v0.5. Revise a specification or plan invalidated by a discovery.
agent: praxis-planner
triggers:
  - user
---

Invoke the Praxis planner subagent to revise a specification or plan invalidated by a discovery.

Use when the project adopts praxis v0.5, v0.4, v0.3, or a compatible v0.2 marker.

The planner will:
- Revise only the named specification or plan artifacts
- Cite the authoritative basis and list affected packages
- Escalate when a change exceeds the authorized scope

Do not use for implementation or review tasks.
