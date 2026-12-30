# Praxis

[![CI](https://github.com/mrcawood/praxis/actions/workflows/ci.yml/badge.svg)](https://github.com/mrcawood/praxis/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

Praxis is a hierarchical implementation workflow for coding agents. It turns an approved implementation objective into bounded work packages, assigns them to fresh roles, requires independent review, and lands accepted work through an explicit merge path.

![Praxis logo and tagline: Hierarchical implementation workflow for coding agents](docs/assets/praxis-header-light.svg#gh-light-mode-only)
![Praxis logo and tagline: Hierarchical implementation workflow for coding agents](docs/assets/praxis-header-dark.svg#gh-dark-mode-only)

## Why Praxis

A single coding-agent session mixes planning, implementation, review, and landing in one context. That makes it hard to keep authority explicit, hard to get an independent review, and hard to run parallel work without overlapping edits.

Praxis separates those concerns. A supervisor sets direction, a coordinator decomposes the objective into write-disjoint work packages, workers implement in isolated workspaces, and a fresh reviewer issues an independent verdict before a git operator lands accepted work. The same protocol scales from one small package to a multi-package program without changing tools.

Use Praxis when a repository change benefits from bounded work packages, independent review before acceptance, parallel work with a safe merge boundary, or explicit evidence for high-rigor work. It is not a good fit for read-only research, live operations or sudo, interactive exploration without acceptance criteria, tiny one-line edits better done directly, or multi-day orchestration with no repository artifacts to anchor state. [docs/usage-modes.md](docs/usage-modes.md) covers selection, fit, and related delegation mechanisms.

## How it works

```mermaid
%%{init: {
  "theme": "base",
  "themeVariables": {
    "background": "#ffffff",
    "primaryColor": "#f6f8fa",
    "primaryTextColor": "#1f2328",
    "primaryBorderColor": "#59636e",
    "lineColor": "#59636e",
    "secondaryColor": "#eaeef2",
    "tertiaryColor": "#ffffff",
    "fontFamily": "Inter, system-ui, sans-serif"
  }
}}%%
flowchart TB
  O[Operator] --> S[Supervisor]
  S --> C[Coordinator]
  C --> P[Planner]
  C --> W[Worker]
  W --> R[Reviewer]
  R -- ACCEPT --> G[Git operator]
  R -- CORRECTION REQUIRED --> W
  R -- BLOCKED --> C
  C --> J[Join verifier]
  G --> J
```

The core roles are supervisor, coordinator, worker, and reviewer. Planner, git operator, and join verifier are assignable roles: planner revises scope or plan when authorized, git operator owns branches and the serial merge queue, and join verifier checks the integrated result for parallel programs. The reviewer is independent of the worker and returns ACCEPT, CORRECTION REQUIRED, or BLOCKED. The full authority model and contracts are in [protocol/hierarchical-implementation-v0.5.md](protocol/hierarchical-implementation-v0.5.md).

Execution tiers scale the process to risk:

| Tier | Use for | Shape |
|---|---|---|
| T0 | One small, localized, reversible change | Direct work under project rules; no delegation or independent review. |
| T1 | One bounded package | Worker, then independent reviewer; scoped confirmation after fixes. |
| T2 | Two or more write-disjoint packages | Coordinator graph, parallel workers in isolated worktrees, serial merge queue, join verifier. |
| T3 | High-rigor, safety, or provenance-grade work | T2 with higher rigor profiles and mandatory join verification. |

## Prerequisites

For the CLI and quick start: Linux or macOS with a POSIX shell, `bash`, `git`, and `python3`, plus network access for the repository clone and the Praxis pin fetch. `uv` is needed only when you initialize the optional Spec Kit integration.

For the workflow itself: a coding-agent harness that can dispatch fresh child agents or subagents. Some harnesses support only one level of child dispatch; Praxis allows the operator-facing context to act as supervisor and coordinator in that case, with workers, reviewers, and other roles remaining fresh children. See the adapter for your harness under `adapters/` before relying on the workflow.

## Quick start

Clone Praxis as a toolkit, then onboard a separate project. The toolkit checkout stays clean; the project gets a `vendor/praxis` submodule pinned to the release tag.

```bash
git clone https://github.com/mrcawood/praxis.git ~/tools/praxis
mkdir -p ~/project && cd ~/project
bash ~/tools/praxis/scripts/praxis init --init-git --opt-in --pin --commit --yes
```

`--init-git` creates the repository, `--opt-in` writes the Praxis marker, `--pin` adds the pinned submodule, and `--commit` commits the onboarding files. In the quick start the project is now opted in and clean. Confirm the project state with:

```bash
bash ~/tools/praxis/scripts/praxis opt-in-status
```

Expected output:

```text
praxis_opt_in=yes
marker=v0.5
speckit_state=no
existing_spec=no
```

`praxis validate` (`scripts/validate.sh`) checks the Praxis toolkit tree, not your project. Run it when you want to verify the checkout itself:

```bash
bash ~/tools/praxis/scripts/praxis validate
# praxis v0.5 validate: OK
```

Next, install the adapter for your harness from `adapters/<harness>/README.md`. Adapter installation adds the Praxis skills, including `praxis-run`, to that harness; `praxis init` does not install them. Then invoke `praxis-run` from the project root with the implementation objective. For example, in a chat harness, ask the agent to use the `praxis-run` skill for the approved objective. `praxis-run` is a skill, not a shell subcommand.

![Synthetic terminal capture showing Praxis init and project opt-in status](docs/assets/praxis-terminal.svg)

## Opt-in and pin

A project opts in when both conditions hold:

- Praxis is pinned at a release tag, normally as the `vendor/praxis` git submodule.
- The project contains the marker `adopts the praxis hierarchical implementation workflow v0.5` in root `AGENTS.md`. An existing accepted marker in another recognized AGENTS file is upgraded in place.

v0.4, v0.3, and v0.2 markers activate v0.5 when the project pins this release; `praxis init --opt-in` upgrades the marker in place. `.specify/` is not an opt-in marker. To opt out, remove the marker. `praxis init --pin` creates the pin from the toolkit's `origin` remote, or from `PRAXIS_PIN_URL` when set.

## Commands

`scripts/praxis` is the dispatcher for the operator CLI:

| Command | What it does | Project files |
|---|---|---|
| `praxis init [options]` | Interactive or scripted onboarding: git init, opt-in marker, pin, optional Spec Kit, optional remote, commit, push. Use `--dry-run --json` to inspect the plan. | Writes only selected onboarding files. |
| `praxis bootstrap [--check-only] [--replace-pin]` | Validates the Praxis tree and checks or installs the pinned `specify` CLI. Use `--replace-pin` only to replace a mismatched installed version. | Never changes the project. |
| `praxis speckit-init --integration <name>` | Explicitly initializes Spec Kit in the current git repository for the named harness integration. Refuses an existing `.specify/`. | Creates `.specify/` and integration files. |
| `praxis opt-in-status [dir]` | Reports whether a project has opted in and whether `.specify/` exists. | Read-only. |
| `praxis validate` | Runs structural and contract checks on the Praxis tree. | Read-only; not a project check. |
| `praxis version` | Prints the Praxis version. | Read-only. |

`praxis-run` is the implementation entry skill and `praxis-init` is the chat-driven onboarding skill. Both are installed by a harness adapter; neither is a `praxis` subcommand.

### Spec Kit is optional

Praxis does not require Spec Kit project state. `praxis bootstrap` guarantees the pinned `specify` CLI is available so that Spec Kit can be used when an operator wants it. If you want to initialize Spec Kit, choose an integration explicitly:

```bash
bash ~/tools/praxis/scripts/praxis init --opt-in --with-speckit --speckit-integration <name> --yes
```

`--with-speckit` requires `--speckit-integration` or `PRAXIS_SPECKIT_INTEGRATION`; Praxis does not choose a default harness. Run `specify init --help` for available integration names. `praxis init` can also initialize a remote through a configured provider command (`PRAXIS_REMOTE_PROVIDER_CMD` or `~/.config/praxis/remote-provider`) with `--create-remote`.

## Adapters and Spec Kit

Harness adapters for Hermes, Cursor, Devin CLI, and OpenCode live under `adapters/` and map the protocol roles and skills to a specific coding-agent harness. They also carry the harness-specific capability limits and install steps. Spec Kit is a separate optional specification front end and integration; it is not a harness adapter.

## Status and limits

v0.5.1 is the release and tag; the protocol minor is v0.5. Supported platforms are Linux and macOS with the shell tools above. Praxis is a repository implementation workflow, not a hosted service and not a live-operations authority. It has no durable run database: multi-day or resumable work must anchor state in repository artifacts, assignments, and git history. Adapter installation is performed by the user. Do not mix a v0.5 skill set with a project pinned to an older protocol, and check the adapter for harness-specific tool-enforcement limits.

Released contracts remain in `protocol/hierarchical-implementation-v0.4.md`, `protocol/hierarchical-implementation-v0.3.md`, and `protocol/hierarchical-implementation-v0.2.md`. This tree is v0.5.

## Layout

```text
VERSION            release version
dependencies.lock  pinned specify CLI
protocol/          v0.5 (normative), released v0.4, v0.3, and v0.2
skills/            core and assignable roles, praxis-run, praxis-init
adapters/          harness adapters and Spec Kit integration
docs/              usage modes, proposals, drill evidence, assets
examples/          work-package template and fixtures
scripts/           praxis dispatcher, bootstrap, speckit-init, init,
                   validate, opt-in-status, lib, tests, drills
```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for change checks and pull request expectations. Report security issues through [SECURITY.md](SECURITY.md).

## License

MIT. See [LICENSE](LICENSE) and [ACKNOWLEDGMENTS.md](ACKNOWLEDGMENTS.md).
