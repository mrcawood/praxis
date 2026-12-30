# OpenCode adapter

This adapter maps Praxis capabilities to OpenCode subagents and Agent Skills.
It does **not** activate Praxis. Activation is a project-local opt-in marker
(protocol §12).

## Install (operator)

### Global installation

Copy or symlink the skill directories, the entry skills, and the subagent
profiles to the global OpenCode paths:

```text
praxis/adapters/opencode/skills/praxis-supervisor-role    →  ~/.config/opencode/skills/praxis-supervisor-role
praxis/adapters/opencode/skills/praxis-coordinator-role   →  ~/.config/opencode/skills/praxis-coordinator-role
praxis/adapters/opencode/skills/praxis-worker-role        →  ~/.config/opencode/skills/praxis-worker-role
praxis/adapters/opencode/skills/praxis-reviewer-role      →  ~/.config/opencode/skills/praxis-reviewer-role
praxis/adapters/opencode/skills/praxis-planner-role       →  ~/.config/opencode/skills/praxis-planner-role
praxis/adapters/opencode/skills/praxis-git-operator-role  →  ~/.config/opencode/skills/praxis-git-operator-role
praxis/adapters/opencode/skills/praxis-join-verifier-role →  ~/.config/opencode/skills/praxis-join-verifier-role
praxis/skills/praxis-run                                  →  ~/.config/opencode/skills/praxis-run
praxis/skills/praxis-init                                 →  ~/.config/opencode/skills/praxis-init

praxis/adapters/opencode/agents/praxis-supervisor.md    →  ~/.config/opencode/agents/praxis-supervisor.md
praxis/adapters/opencode/agents/praxis-coordinator.md   →  ~/.config/opencode/agents/praxis-coordinator.md
praxis/adapters/opencode/agents/praxis-worker.md        →  ~/.config/opencode/agents/praxis-worker.md
praxis/adapters/opencode/agents/praxis-reviewer.md      →  ~/.config/opencode/agents/praxis-reviewer.md
praxis/adapters/opencode/agents/praxis-planner.md       →  ~/.config/opencode/agents/praxis-planner.md
praxis/adapters/opencode/agents/praxis-git-operator.md  →  ~/.config/opencode/agents/praxis-git-operator.md
praxis/adapters/opencode/agents/praxis-join-verifier.md →  ~/.config/opencode/agents/praxis-join-verifier.md
```

### Project installation (for team adoption)

Use the same mapping under `.opencode/skills/` and `.opencode/agents/`.

Do not overwrite other skills or agents. Restart the OpenCode session after
install. Skill directory names MUST match the skill `name` in each
`SKILL.md` (OpenCode rejects mismatches).

Or run the installer from the praxis root:

```text
bash scripts/install-praxis-opencode.sh
```

## Invocation control

OpenCode has no per-skill `disable-model-invocation` field; unknown skill
frontmatter is ignored. To keep the model from loading role skills without
operator consent, gate the `skill` permission by pattern in `opencode.json`
(global or project):

```json
{
  "$schema": "https://opencode.ai/config.json",
  "permission": {
    "skill": {
      "*": "allow",
      "praxis-*-role": "ask"
    }
  }
}
```

`praxis-run` and `praxis-init` stay model-invocable. Invoke role skills only
when the project has adopted v0.5 (or a compatible v0.4, v0.3, or v0.2 marker).
Installing these skills and agents MUST NOT initialize Spec Kit and MUST NOT
rewrite project files.

## Models

The subagent profiles intentionally set no `model`. OpenCode subagents inherit
the model of the primary agent that invoked them. Pin per agent in your own
`opencode.json` if you want fixed models.

## Bootstrap vs project init

`scripts/praxis bootstrap` validates Praxis and the pinned `specify` CLI. It
does not write OpenCode skills or agents and does not create `.specify/`.

`scripts/praxis speckit-init --integration <name>` is a separate, explicit
project operation. It uses upstream `specify init --here --integration <name>
--non-interactive --force --ignore-agent-tools`.

`scripts/praxis init` is the operator onboarding command. It detects project
state and applies selected operations (repository init, provider remote, pin,
marker, Spec Kit, commit). The `praxis-init` skill drives it non-interactively
from a chat session after operator confirmation.

## Capability map

| Protocol capability | OpenCode mapping |
|---|---|
| Fresh context | Subagents run in fresh child sessions (Task tool or `@mention`) |
| Child dispatch | Subagent-to-subagent delegation is not assumed. Where the harness cannot nest dispatch, protocol §4 allows the operator-facing context to act as supervisor and coordinator; workers, reviewers, planner, git operator, and join verifier are fresh sessions |
| Isolated workspace | One git worktree per parallel work package, named in the assignment |
| Tool access | Per-agent `permission` blocks: supervisor is read-only, coordinator/reviewer/join verifier are read plus read-only git, git operator is read plus landing git, planner has no shell, worker inherits operator policy |
| Independent review | Fresh `praxis-reviewer` subagent; scoped confirmation after fixes |
| Evidence capture | Worker, reviewer, git operator, and join verifier cite files and command output in-repo |

## Authority and role separation

Where the harness can nest dispatch, the hierarchy is:

```text
Supervisor (primary or subagent)
    ↓
Coordinator
    ├── Worker          (fresh session per package)
    ├── Reviewer        (fresh session per package)
    ├── Git operator    (accepted work only)
    ├── Join verifier   (T2 and T3, integrated tree)
    └── Planner         (through the supervisor)
```

On a one-level install, the operator-facing session acts as supervisor and
coordinator under protocol §4. Worker and reviewer MUST remain separate
sessions at every tier that uses them.

## Architecture

This adapter mirrors the Devin CLI adapter's Option 2 (skills + custom
subagents), expressed in OpenCode terms:

- **Subagent profiles** (`agents/praxis-*.md`) define each role's prompt and
  permission envelope. The file name becomes the agent name.
- **Skills** (`skills/praxis-*-role/SKILL.md`) are discoverable entry points
  that instruct the invoking agent to delegate to the matching subagent.
  `praxis-run` and `praxis-init` are entry skills installed from
  `praxis/skills/`.
- Subagents run in child sessions, giving each role fresh context.
- Role authority is enforced through `permission` blocks (for example the
  reviewer has `edit: deny`).

## Do not

- Write `~/.config/opencode/skills` or `~/.config/opencode/agents` from an
  agent unless the operator asked.
- Treat loading a skill as opt-in for a project.
- Put host inventory in these files.
- Copy GitHub Spec Kit skills into the Praxis skill directories.
- Modify the protocol or role contracts without understanding the impact.
