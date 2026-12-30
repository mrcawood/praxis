# Cursor adapter

This adapter maps Praxis capabilities to Cursor Agent Skills and agents. It
does **not** activate Praxis. Activation is a project-local opt-in marker
(protocol §12).

## Install (operator)

Copy or symlink the nine skill directories into the Cursor skills path, and
the six role agents into the Cursor agents path:

```text
praxis/skills/supervisor      →  ~/.cursor/skills/praxis-supervisor
praxis/skills/coordinator     →  ~/.cursor/skills/praxis-coordinator
praxis/skills/worker          →  ~/.cursor/skills/praxis-worker
praxis/skills/reviewer        →  ~/.cursor/skills/praxis-reviewer
praxis/skills/planner         →  ~/.cursor/skills/praxis-planner
praxis/skills/git-operator    →  ~/.cursor/skills/praxis-git-operator
praxis/skills/join-verifier   →  ~/.cursor/skills/praxis-join-verifier
praxis/skills/praxis-run      →  ~/.cursor/skills/praxis-run
praxis/skills/praxis-init     →  ~/.cursor/skills/praxis-init

praxis/adapters/cursor/agents/praxis-coordinator.md   →  ~/.cursor/agents/praxis-coordinator.md
praxis/adapters/cursor/agents/praxis-worker.md        →  ~/.cursor/agents/praxis-worker.md
praxis/adapters/cursor/agents/praxis-reviewer.md      →  ~/.cursor/agents/praxis-reviewer.md
praxis/adapters/cursor/agents/praxis-planner.md       →  ~/.cursor/agents/praxis-planner.md
praxis/adapters/cursor/agents/praxis-git-operator.md  →  ~/.cursor/agents/praxis-git-operator.md
praxis/adapters/cursor/agents/praxis-join-verifier.md →  ~/.cursor/agents/praxis-join-verifier.md
```

Do not overwrite other skills or agents. Restart the Cursor session after
install.

The supervisor session, or `praxis-run`, sets the execution tier (T0 to T3)
and rigor (L1 to L3). It launches `praxis-coordinator` once per major work
package. The coordinator builds the work-package graph, launches workers in
separate worktrees for dependency-ready write-disjoint packages, launches a
fresh reviewer per package, requests `praxis-git-operator` for accepted work,
and on T2 and T3 launches `praxis-join-verifier` on the integrated tree. A
coordinator requests `praxis-planner` through the supervisor. Do not ask the
operator to copy those prompts.

Role skills use `disable-model-invocation: true`. `praxis-run` and
`praxis-init` stay model-invocable. Invoke role skills only when the project
has adopted v0.5 (or a compatible v0.4, v0.3, or v0.2 marker).

Installing these global skills MUST NOT initialize Spec Kit and MUST NOT
rewrite project files.

## Bootstrap vs project init

`scripts/praxis bootstrap` validates Praxis and the pinned `specify` CLI. It
does not write Cursor skills and does not create `.specify/`.

`scripts/praxis speckit-init --integration cursor-agent` is a separate,
explicit project operation. It uses upstream `specify init --here --integration
cursor-agent --non-interactive --force --ignore-agent-tools`.

`scripts/praxis init` is the operator onboarding command. It detects project
state, optionally initializes git and a provider remote, adds the pin, writes
the opt-in marker, initializes Spec Kit, and commits onboarding files. In a
chat session the model-invocable `praxis-init` skill drives the same engine
non-interactively after operator confirmation.

## Capability map

| Protocol capability | Cursor mapping |
|---|---|
| Fresh context | Task tool launch of a fresh role agent. No `resume` and no self-fork |
| Child dispatch | Supervisor launches coordinator; coordinator launches workers, reviewers, git operator, and join verifier |
| Isolated workspace | One git worktree per parallel work package, named in the assignment |
| Independent review | Fresh `praxis-reviewer` launch; scoped confirmation after fixes |
| Tool access | Cursor shell and repo tools, subject to project rules. Reviewer and join verifier agents are read-only |
| Evidence capture | Worker, reviewer, git operator, and join verifier cite files and command output in-repo |

## Do not

- Write `~/.cursor/skills` or `~/.cursor/agents` from an agent unless the operator asked.
- Ask the operator to copy a role assignment into another chat.
- Treat loading a skill as opt-in for a project.
- Put host inventory in these files.
- Copy GitHub Spec Kit skills into the Praxis skill directories.
