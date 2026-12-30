---
name: praxis-join-verifier-role
description: Invoke Praxis join-verifier for hierarchical implementation workflow v0.5. Verify the integrated result on T2 and T3.
agent: praxis-join-verifier
triggers:
  - user
---

Invoke the Praxis join-verifier subagent to verify the integrated result on T2 and T3.

Use when the project adopts praxis v0.5, v0.4, v0.3, or a compatible v0.2 marker.

The join-verifier will:
- Run the named join checks on the integrated tree
- Account for every check with evidence
- Return INTEGRATED, FIX_REQUIRED, or BLOCKED

Do not use for implementation or per-package review.
