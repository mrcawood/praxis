# Changelog

All notable changes to Praxis are recorded here.

## Unreleased

- Made Spec Kit integration explicit. `--with-speckit` now requires
  `--speckit-integration <name>` or `PRAXIS_SPECKIT_INTEGRATION`; Praxis no
  longer selects a default harness integration or dependency lock value.
- Rewrote the README to state the problem, workflow, command surface, opt-in
  semantics, and limits from a first-time reader's point of view.
- Changed the macOS CI runner from `macos-latest` to `macos-15-intel` to avoid
  arm64 runner capacity queues.
- Fixed JSON dry-run output on macOS bash 3.2 by guarding empty array
  expansion.

## 0.5.0

- Added the v0.5 hierarchical implementation protocol with four core roles and
  three assignable roles.
- Added execution tiers T0 to T3 and a parallel fan-out and join contract.
- Added `praxis init` project onboarding and the `praxis-init` entry skill.
- Added the Hermes, Cursor, Devin CLI, OpenCode, and Spec Kit adapters.
- Expanded validation, drills, and protocol examples.

## 0.4.0

- Added execution tiers, assignable roles, and the `praxis-run` entry skill.
- Added the Cursor and Devin CLI adapters and the immutability gate.

## 0.3.0

- Added the v0.3 protocol and the Spec Kit bootstrap path.

## 0.2.0

- Initial public protocol, four role skills, and adapter structure.
