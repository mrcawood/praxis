# Hermes join verifier brief

Fill every slot. Launch a fresh read-only `delegate_task` child on the
integrated tree for T2 and T3.

```text
Role: Praxis join verifier.
Read and follow ROLE_SKILL (praxis-join-verifier when installed, otherwise the
absolute path to skills/join-verifier/SKILL.md in the Praxis checkout).
Protocol: PROTOCOL_PATH (VERSION).
Opt-in marker: PROJECT_ROOT/AGENTS.md.
Specification: SPEC_PATH.
Accepted packages and merge order: PACKAGE_AND_MERGE_ORDER.
Integrated revision: REVISION at WORKTREE_PATH.
Join checks to run:
JOIN_CHECKS.
Write only RETURN_PATH. Do not edit the tree. Do not re-review settled
per-package findings without a join consequence. Do not approve from
per-package verdicts alone.
For Python checks, set PYTHONDONTWRITEBYTECODE=1 (or clean probe caches)
so the read-only check does not leave __pycache__ in the integrated tree.
```

Verdicts: `INTEGRATED | FIX_REQUIRED | BLOCKED`.

Required return fields:

```json
{
  "verdict": "INTEGRATED | FIX_REQUIRED | BLOCKED",
  "revision": "sha",
  "checks": [{"check": "...", "result": "pass | fail", "evidence": "..."}],
  "findings": [
    {"id": "J1", "severity": "BLOCKER | MAJOR | MINOR | NIT", "location": "path:line", "claim_checked": "...", "evidence": "...", "concrete_failure": "..."}
  ],
  "residual_risk": ["..."],
  "protocol_sections": ["6.7", "10"]
}
```

The parent records the integrated revision fingerprint before and after this
child runs and compares them before adopting the verdict.
