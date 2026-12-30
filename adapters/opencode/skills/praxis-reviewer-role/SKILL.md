---
name: praxis-reviewer-role
description: Invoke Praxis reviewer for hierarchical implementation workflow v0.5. Review a package or perform a scoped confirmation.
metadata:
  workflow: praxis-hierarchical-implementation-v0.5
  role: reviewer
---

Delegation entry point for the Praxis reviewer role.

Use when the project adopts praxis v0.5, v0.4, v0.3, or a compatible v0.2 marker.

Delegate the task to the `praxis-reviewer` subagent (via the Task tool or an
`@praxis-reviewer` mention). Do not perform the reviewer role in this context;
subagents run in a fresh child session, which the role requires.

The reviewer will:
- Review at the tier's depth
- Decide ACCEPT, ACCEPT WITH NON-BLOCKING FINDINGS, REJECT / CORRECTION REQUIRED, or BLOCKED / INSUFFICIENT EVIDENCE
- Perform scoped confirmation after a revision

Do not use for implementation tasks.
