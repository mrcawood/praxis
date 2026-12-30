# Hermes planner brief

Fill every slot. Launch a fresh `delegate_task` child when a discovery
invalidates the specification, plan, or task decomposition.

```text
Role: Praxis planner.
Read and follow ROLE_SKILL (praxis-planner when installed, otherwise the
absolute path to skills/planner/SKILL.md in the Praxis checkout).
Protocol: PROTOCOL_PATH (VERSION).
Opt-in marker: PROJECT_ROOT/AGENTS.md.
Trigger: DISCOVERY_AND_EVIDENCE.
Authorized scope for revision: AUTHORIZED_SCOPE.
Artifacts to revise: ARTIFACT_PATHS.
Authoritative sources: SOURCE_PATHS.
Workspace: WORKTREE_PATH.
Write only the named artifacts and RETURN_PATH.
Do not implement product changes, assign work packages, review, or launch
other roles.
```

Required return fields:

```json
{
  "trigger": "discovery and evidence",
  "revised_artifacts": ["path"],
  "change_summary": [{"path": "path:line", "change": "...", "basis": "authoritative source"}],
  "affected_packages": ["WP_ID"],
  "unresolved": ["..."],
  "escalation": "none | what needs authority beyond scope",
  "protocol_sections": ["6.5"]
}
```

Return an escalation instead of writing a change that exceeds the authorized
scope.
