# Hermes worker brief

Fill every slot. Launch one fresh child per work package with `delegate_task`.
Pass this text as `goal` or `context`. Do not include the parent conversation.

```text
Role: Praxis worker for work package WP_ID.
Read and follow ROLE_SKILL (praxis-worker when installed, otherwise the
absolute path to skills/worker/SKILL.md in the Praxis checkout).
Protocol: PROTOCOL_PATH (VERSION).
Opt-in marker: PROJECT_ROOT/AGENTS.md.
Assignment: ASSIGNMENT_PATH. Read it fully before editing.
Workspace: WORKTREE_PATH on branch BRANCH. Edit only permitted write paths:
WRITE_PATHS. If WORKTREE_PATH is missing, stop and report.
Run listed sensors and record pass or fail:
SENSOR_COMMANDS.
For Python sensors, set PYTHONDONTWRITEBYTECODE=1 where possible so cache
artifacts do not clutter the worktree.
Write the return to RETURN_PATH (outside the reviewed surface) and also
return the same content as your summary.
Do not review your own work, do not commit, push, or merge unless the
assignment grants git authority, do not edit outside WRITE_PATHS, and do not
message other workers.
```

Required return fields:

```json
{
  "package": "WP_ID",
  "status": "COMPLETE | BLOCKED",
  "changed_files": ["path"],
  "sensors": [{"command": "cmd", "result": "pass | fail", "output": "excerpt"}],
  "limitations": ["..."],
  "deviations": ["..."],
  "blockers": ["..."],
  "revision": "commit or manifest identifier",
  "evidence_pointers": ["path"],
  "protocol_sections": ["6.3", "7", "8", "10"]
}
```
