---
name: praxis-reviewer-role
description: Invoke Praxis reviewer for hierarchical implementation workflow v0.5. Review a package or perform a scoped confirmation.
agent: praxis-reviewer
triggers:
  - user
---

Invoke the Praxis reviewer subagent to review a package or perform a scoped confirmation.

Use when the project adopts praxis v0.5, v0.4, v0.3, or a compatible v0.2 marker.

The reviewer will:
- Review at the tier's depth
- Decide ACCEPT, ACCEPT WITH NON-BLOCKING FINDINGS, REJECT / CORRECTION REQUIRED, or BLOCKED / INSUFFICIENT EVIDENCE
- Perform scoped confirmation after a revision

Do not use for implementation tasks.
