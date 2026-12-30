# Spec Kit adapter

A valid Praxis installation MUST provide the pinned `specify` CLI (see
`dependencies.lock` and `scripts/praxis bootstrap`).

Project-local Spec Kit state is optional. Praxis MAY consume GitHub Spec Kit
artifacts when they exist. Spec Kit does not own implementation execution.

## CLI vs project

| Operation | Creates `.specify/` | Activates Praxis |
|---|---|---|
| `scripts/praxis bootstrap` | no | no |
| `scripts/praxis speckit-init --integration <name>` | yes, current repo only | no |
| Praxis opt-in marker in `AGENTS.md` | no | yes |

## Consume

| Artifact | Role |
|---|---|
| constitution | Stable principles (not inventory) |
| `spec.md` | Feature requirements |
| `plan.md` | Intended approach; project authority still wins |
| `tasks.md` | Advisory only. Coordinator may reorder or split. |
| analyze output | Optional supervisor/coordinator preflight |

## Forbid

Do **not** use `/speckit.implement` as the Praxis executor.

`/speckit.converge` is not a required step. A read-only gap report MAY inform
the coordinator. It is not a worker assignment until the coordinator writes
one.

## Custom checklists

Reviewer-owned. Spec Kit checklists do not replace the reviewer contract.

## Constitution vs development context

Keep the three-layer split from protocol §14. Praxis does not embed host
inventory. Infrastructure-dependent projects SHOULD require plans that affect
live services to consult a project-declared development-context entry.
That path is not part of generic Praxis behavior.

## Explicit init

From the target repository, after bootstrap:

```text
bash /path/to/praxis/scripts/praxis speckit-init --integration <name>
```

Equivalent upstream command (pinned Spec Kit v1.0.1; choose the integration
explicitly):

```text
specify init --here --integration <name> --non-interactive --force --ignore-agent-tools
```
