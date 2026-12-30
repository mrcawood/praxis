# Devin CLI adapter

This adapter maps Praxis capabilities to Devin CLI skills and custom subagent
profiles. It does **not** activate Praxis. Activation is a project-local
opt-in marker (protocol §12).

## Install (operator)

### Global installation (recommended for methodology adoption)

Copy or symlink the skill directories, the entry skills, and the subagent
profiles to the global Devin CLI paths:

```text
praxis/adapters/devin-cli/skills/praxis-supervisor-role    →  ~/.config/devin/skills/praxis-supervisor-role
praxis/adapters/devin-cli/skills/praxis-coordinator-role   →  ~/.config/devin/skills/praxis-coordinator-role
praxis/adapters/devin-cli/skills/praxis-worker-role        →  ~/.config/devin/skills/praxis-worker-role
praxis/adapters/devin-cli/skills/praxis-reviewer-role      →  ~/.config/devin/skills/praxis-reviewer-role
praxis/adapters/devin-cli/skills/praxis-planner-role       →  ~/.config/devin/skills/praxis-planner-role
praxis/adapters/devin-cli/skills/praxis-git-operator-role  →  ~/.config/devin/skills/praxis-git-operator-role
praxis/adapters/devin-cli/skills/praxis-join-verifier-role →  ~/.config/devin/skills/praxis-join-verifier-role
praxis/skills/praxis-run                                   →  ~/.config/devin/skills/praxis-run
praxis/skills/praxis-init                                  →  ~/.config/devin/skills/praxis-init

praxis/adapters/devin-cli/agents/praxis-supervisor.md    →  ~/.config/devin/agents/praxis-supervisor.md
praxis/adapters/devin-cli/agents/praxis-coordinator.md   →  ~/.config/devin/agents/praxis-coordinator.md
praxis/adapters/devin-cli/agents/praxis-worker.md        →  ~/.config/devin/agents/praxis-worker.md
praxis/adapters/devin-cli/agents/praxis-reviewer.md      →  ~/.config/devin/agents/praxis-reviewer.md
praxis/adapters/devin-cli/agents/praxis-planner.md       →  ~/.config/devin/agents/praxis-planner.md
praxis/adapters/devin-cli/agents/praxis-git-operator.md  →  ~/.config/devin/agents/praxis-git-operator.md
praxis/adapters/devin-cli/agents/praxis-join-verifier.md →  ~/.config/devin/agents/praxis-join-verifier.md
```

### Project installation (for team adoption)

Use the same mapping under `.devin/skills/` and `.devin/agents/`.

Do not overwrite other skills or agents. Restart the Devin CLI session after
install. Or run the installer from the praxis root:

```text
bash scripts/install-praxis-devin-cli.sh
```

Role wrappers use `triggers: [user]` to prevent auto-invocation. `praxis-run`
and `praxis-init` stay model-invocable. Invoke role skills only when the
project has adopted v0.5 (or a compatible v0.4, v0.3, or v0.2 marker).

Installing these global skills MUST NOT initialize Spec Kit and MUST NOT
rewrite project files.

## Bootstrap vs project init

`scripts/praxis bootstrap` validates Praxis and the pinned `specify` CLI. It
does not write Devin CLI skills and does not create `.specify/`.

`scripts/praxis speckit-init --integration <name>` is a separate, explicit
project operation. It uses upstream `specify init --here --integration <name>
--non-interactive --force --ignore-agent-tools`.

`scripts/praxis init` is the operator onboarding command. It detects project
state and applies selected operations (repository init, provider remote, pin,
marker, Spec Kit, commit). The `praxis-init` skill drives it non-interactively
from a chat session after operator confirmation.

## Capability map

| Protocol capability | Devin CLI mapping |
|---|---|
| Fresh context | Subagent isolation (independent conversation chains) |
| Child dispatch | Skills with `agent: <profile>` reference custom subagents; coordinator launches workers, reviewers, git operator, and join verifier |
| Isolated workspace | One git worktree per parallel work package, named in the assignment |
| Tool access | Devin CLI tool permissions via `allowed-tools` and `permissions`; reviewer and join verifier cannot write |
| Independent review | Fresh reviewer subagent; scoped confirmation after fixes |
| Evidence capture | Worker, reviewer, git operator, and join verifier cite files and command output in-repo |

## Architecture

This adapter uses **Option 2 (Skills + Custom Subagents)** for role isolation:

- **Custom subagent profiles** (`agents/praxis-*.md`) define each role's
  prompt, tool access, and permissions.
- **Skills** (`skills/*/SKILL.md`) are user-invokable entry points that
  reference a subagent profile via `agent: <profile>`. `praxis-run` and
  `praxis-init` are entry skills installed from `praxis/skills/`.
- Subagents run with independent conversation chains, giving each role fresh
  context.
- Role authority is enforced through subagent permissions (for example the
  reviewer cannot write).

## Do not

- Write `~/.config/devin/skills` or `~/.config/devin/agents` from an agent unless the operator asked.
- Treat loading a skill as opt-in for a project.
- Put host inventory in these files.
- Copy GitHub Spec Kit skills into the Praxis skill directories.
- Modify the protocol or role contracts without understanding the impact.
