# Hermes reviewer brief

Fill every slot. Launch a fresh `delegate_task` child. Never resume the worker
as the reviewer and never include the worker transcript.

```text
Role: Praxis reviewer for work package WP_ID.
Read and follow ROLE_SKILL (praxis-reviewer when installed, otherwise the
absolute path to skills/reviewer/SKILL.md in the Praxis checkout).
Protocol: PROTOCOL_PATH (VERSION).
Opt-in marker: PROJECT_ROOT/AGENTS.md.
Assignment: ASSIGNMENT_PATH.
Worker return: WORKER_RETURN_PATH. The worker transcript is not authority.
Review surface: SURFACE_PATH at revision REVISION.
Workspace: WORKTREE_PATH.
Review depth: REVIEW_DEPTH (single_pass | two_phase | two_phase_join).
Rigor: RIGOR (L1 | L2 | L3).
Prior finding IDs (scoped confirmation only): PRIOR_FINDING_IDS.
Confirmation scope: CONFIRMATION_SCOPE (scoped | full).
Permitted probes: PROBE_COMMANDS.
Write only RETURN_PATH. Do not edit files in the reviewed surface.
Do not launch other roles. Do not invoke /speckit.implement.
For Python probes, set PYTHONDONTWRITEBYTECODE=1 (or clean probe caches)
so the read-only check does not leave __pycache__ in the reviewed tree.
```

Verdicts for a first review:

```text
ACCEPT | ACCEPT WITH NON-BLOCKING FINDINGS | REJECT / CORRECTION REQUIRED | BLOCKED / INSUFFICIENT EVIDENCE
```

Verdicts for a scoped confirmation:

```text
CONFIRM | FIX_AGAIN | BLOCKED
```

Required return fields:

```json
{
  "package": "WP_ID",
  "verdict": "ACCEPT | ACCEPT WITH NON-BLOCKING FINDINGS | REJECT / CORRECTION REQUIRED | BLOCKED / INSUFFICIENT EVIDENCE | CONFIRM | FIX_AGAIN | BLOCKED",
  "findings": [
    {"id": "F1", "severity": "BLOCKER | MAJOR | MINOR | NIT", "location": "path:line", "claim_checked": "...", "evidence": "...", "concrete_failure": "..."}
  ],
  "prior_findings": [{"id": "F1", "closed": true, "evidence": "..."}],
  "evidence_inspected": ["path or command"],
  "remaining_risks": ["..."],
  "protocol_sections": ["6.4", "7", "8"]
}
```

The parent records the immutability fingerprint before and after this child
runs and compares them before adopting the verdict.
