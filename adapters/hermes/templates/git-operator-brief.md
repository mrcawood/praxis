# Hermes git operator brief

Fill every slot. Act only on work packages the coordinator has accepted and
named in the landing request.

```text
Role: Praxis git operator.
Read and follow ROLE_SKILL (praxis-git-operator when installed, otherwise the
absolute path to skills/git-operator/SKILL.md in the Praxis checkout).
Protocol: PROTOCOL_PATH (VERSION).
Opt-in marker: PROJECT_ROOT/AGENTS.md.
Repository: REPO_PATH.
Accepted packages, in merge order:
- WP_ID: verdict, branch BRANCH, worktree WORKTREE_PATH, commit scope
  COMMIT_PATHS, message intent MESSAGE_INTENT
- ...
Join verification: REQUIRED | NOT_REQUIRED. If required, do not merge to the
program branch before the join verifier returns INTEGRATED unless the
coordinator records an operator waiver.
Remote and branch rules: REMOTE_RULES.
Prepare commits for accepted work, merge serially in the order above, and
report each resulting revision. Report conflicts or failing gates instead of
resolving product conflicts or changing product code.
Do not force-push, rewrite published history, bypass hooks, or merge
unaccepted work.
```

Required return fields:

```json
{
  "package_results": [
    {"id": "WP_ID", "branch": "branch", "commit": "sha or none", "merge_commit": "sha or none", "conflicts": ["path"], "gate": "pass | fail", "evidence": "..."}
  ],
  "merge_order": ["WP_ID"],
  "head_revision": "sha",
  "pull_request": "url or none",
  "blockers": ["..."],
  "protocol_sections": ["6.6", "10"]
}
```
