---
name: praxis-git-operator-role
description: Invoke Praxis git-operator for hierarchical implementation workflow v0.5. Land accepted work through the serial merge queue.
agent: praxis-git-operator
triggers:
  - user
---

Invoke the Praxis git-operator subagent to land accepted work through the serial merge queue.

Use when the project adopts praxis v0.5, v0.4, v0.3, or a compatible v0.2 marker.

The git-operator will:
- Commit accepted work within the named scope
- Merge serially in the recorded dependency order
- Report conflicts and failing gates instead of changing product code

Do not use for implementation or acceptance decisions.
