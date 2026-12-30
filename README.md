# Praxis

[![CI](https://github.com/mrcawood/praxis/actions/workflows/ci.yml/badge.svg)](https://github.com/mrcawood/praxis/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

Hierarchical implementation workflow for coding agents. Explicit opt-in.

![Praxis logo and tagline: Hierarchical implementation workflow for coding agents](docs/assets/praxis-header-light.svg#gh-light-mode-only)
![Praxis logo and tagline: Hierarchical implementation workflow for coding agents](docs/assets/praxis-header-dark.svg#gh-dark-mode-only)

## Quick start

Prerequisites: Linux or macOS with a POSIX shell, `bash`, `git`, `python3`,
and `uv` for the pinned Spec Kit CLI install. Network access is needed once to
install `specify`.

```bash
git clone https://github.com/mrcawood/praxis.git ~/tools/praxis
mkdir ~/project && cd ~/project
bash ~/tools/praxis/scripts/praxis init --init-git --opt-in --with-speckit --pin --yes
bash ~/tools/praxis/scripts/validate.sh
```

Expected validation output:

```text
praxis v0.5 validate: OK
```

`praxis init` can initialize a git repository, create a remote through a
configured provider command, pin Praxis, write the marker, initialize Spec
Kit, and commit onboarding files. Interactive mode detects existing state and
confirms before changing anything. It never creates `.specify/` from
`praxis bootstrap` and never edits project files from `praxis-run`.

![Synthetic terminal capture showing Praxis init and validation output](docs/assets/praxis-terminal.svg)

The marker written by `praxis init` is:

```text
adopts the praxis hierarchical implementation workflow v0.5
```

Existing v0.4, v0.3, and v0.2 markers activate v0.5 when the project pins this
release. Read `protocol/hierarchical-implementation-v0.5.md` next, optionally
install a harness adapter from `adapters/<harness>/README.md`, and invoke
`praxis-run` with the implementation objective or follow a role skill.

## Features

- Four core roles (supervisor, coordinator, worker, reviewer) and three
  assignable roles (planner, git operator, join verifier).
- Execution tiers T0 to T3, a parallel fan-out and join contract, and
  `praxis init` project onboarding.
- `praxis-run` is the implementation entry skill and `praxis-init` is the
  onboarding entry skill.
- A valid Praxis installation guarantees that the pinned GitHub Spec Kit CLI
  (`specify`) is available. Spec Kit initialization and use inside a project
  remain optional and explicit.
- Adapters for Hermes, Cursor, Devin CLI, OpenCode, and Spec Kit.
- This repository is methodology only. It contains no private infrastructure
  inventory. Pin a tagged SHA in consuming projects; a git submodule is the
  recommended pin.

## Architecture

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
  S[Supervisor] --> C[Coordinator]
  C --> P[Planner]
  C --> W[Worker]
  W --> R[Reviewer]
  R -- ACCEPT --> G[Git operator]
  R -- REVISE or BLOCK --> W
  C --> J[Join verifier]
  G --> J
```

The coordinator owns decomposition and integration. Workers implement bounded
work packages, reviewers issue an independent verdict, and the git operator
lands accepted work. The join verifier checks the combined result when a
program splits into parallel packages.

## Status

v0.5.0 is the released protocol. It is not a Cursor marketplace package.
Adapter install is documented per harness under `adapters/` and is
operator-driven.

Supported platforms are Linux and macOS with a POSIX shell, `bash`, `git`,
`python3`, and `uv` for the pinned `specify` CLI. Known limits: Praxis is a
repository implementation workflow, not a hosted service or a live-operations
authority; it has no durable run database, and multi-day orchestration needs
repository artifacts to anchor state.

Released contracts remain in `protocol/hierarchical-implementation-v0.4.md`,
`protocol/hierarchical-implementation-v0.3.md`, and
`protocol/hierarchical-implementation-v0.2.md`. Do not treat this tree as
v0.4 or older.

## Distinctions

```text
Praxis bootstrap
    guarantees Spec Kit CLI availability; leaves the project unchanged

Praxis init
    operator onboarding: selects and performs pin, opt-in, Spec Kit, commit

Praxis project opt-in
    explicitly chooses whether Praxis governs implementation

Spec Kit use
    remains optional even inside an opted-in Praxis project
```

## Layout

```text
VERSION         0.5.0
dependencies.lock   pinned specify CLI
protocol/       v0.5 (normative), released v0.4, v0.3, and v0.2
skills/         four core roles, three assignable roles, praxis-run, praxis-init
adapters/       Hermes, Cursor, Devin CLI, OpenCode, Spec Kit
docs/           proposals, drill evidence, usage modes
examples/       templates and fixtures
scripts/        bootstrap, speckit-init, init, validate, harness installers
```

## Contributing

See `CONTRIBUTING.md` for change checks and pull request expectations. Report
security issues through `SECURITY.md`.

## License

MIT. See `LICENSE` and `ACKNOWLEDGMENTS.md`.
