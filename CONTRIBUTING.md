# Contributing

Praxis is a protocol and adapter toolkit. Keep changes focused, testable, and
consistent across the released protocol versions and harness adapters.

## Before opening a pull request

1. Run the repository checks:

   ```bash
   bash scripts/validate.sh
   ```

2. If you changed a script, also run a shell syntax check:

   ```bash
   bash -n scripts/*.sh scripts/praxis
   ```

3. Keep role behaviour aligned with the normative protocol in `protocol/`.
   When a protocol contract changes, update the matching role skills,
   adapters, examples, and validation checks in the same change.

## Pull request expectations

- Explain the behaviour changed, the affected roles or adapters, and the
  checks you ran.
- Keep public examples generic. Do not include private host names, internal
  project names, credentials, or personal data.
- Do not commit generated caches, local environment files, or secrets.
- Update `CHANGELOG.md` for user-visible changes.
- Keep commit messages concise and imperative.

## Reporting issues

Use GitHub issues for reproducible bugs and documentation gaps. Report
security-sensitive issues privately as described in `SECURITY.md`.
