---
name: praxis-init
description: >-
  Operator onboarding for Praxis. Use when the operator says "praxis init",
  asks to opt a repository into Praxis, or set up Spec Kit for a Praxis
  project. Drives the praxis init script non-interactively from a chat session.
---

# Praxis init

Operator entry skill for onboarding a repository with `scripts/praxis init`.
This is not a Praxis role and does not implement or review work.

## Gate

1. Find the project root.
2. Locate the Praxis checkout: prefer the project's pinned `vendor/praxis`,
   otherwise the operator's Praxis checkout.
3. Load project-local instructions.
4. Confirm the operator wants project state changes: marker, Spec Kit,
   pin, repository creation, or commit. `praxis-run` requires an existing
   marker; this skill is how a project gets one.

## Flow in a chat session

`--yes` accepts only the flags that were requested. Never combine `--yes`
with interactive defaults.

1. Inspect:
   `bash <praxis>/scripts/praxis init --dry-run --json`
2. Present the detected state and each available operation with its effect:
   opt-in marker, Spec Kit init, pin, repository creation, and commit. Ask
   the operator which to apply. Use questions or a direct prompt; do not
   assume.
3. Run only the confirmed options, for example:
   `bash <praxis>/scripts/praxis init --opt-in --yes`. If the operator also
   confirmed Spec Kit, add `--with-speckit --speckit-integration <name>`.
4. Read back the validation block, confirm marker and Spec Kit state with
   `praxis opt-in-status`, report changed paths, and give the next
   `praxis-run` command.

## Rules

- Never edit the project marker or create `.specify/` by hand; the script
  performs every project write with visible diffs and idempotent checks.
- Never run interactive mode from a chat session. Interactive mode is for a
  human terminal (`praxis init` when stdin is a TTY).
- Do not create a remote repository unless a local provider is configured
  and the operator confirmed it. Do not print or commit credentials.
- If a step needs operator credentials or host action, stop and hand back one
  paste-ready command with the required flags.
- Do not run `praxis init` inside a `praxis-run` implementation; onboarding is
  a separate operator action.
- Do not collapse consent: opt-in and Spec Kit remain independently selectable.
  Interactive mode preselects opt-in only and asks for an integration when
  Spec Kit is toggled on.

## Output

Selected options, actions performed, files changed, validation result,
opt-in status, and next command.
