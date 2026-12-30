---
name: praxis-git-operator-role
description: Invoke Praxis git-operator for hierarchical implementation workflow v0.5. Land accepted work through the serial merge queue.
metadata:
  workflow: praxis-hierarchical-implementation-v0.5
  role: git-operator
---

Delegation entry point for the Praxis git-operator role.

Use when the project adopts praxis v0.5, v0.4, v0.3, or a compatible v0.2 marker.

Delegate the task to the `praxis-git-operator` subagent (via the Task tool or an
`@praxis-git-operator` mention). Do not perform the git-operator role in this context;
subagents run in a fresh child session, which the role requires.

The git-operator will:
- Commit accepted work within the named scope
- Merge serially in the recorded dependency order
- Report conflicts and failing gates instead of changing product code

Do not use for implementation or acceptance decisions.
