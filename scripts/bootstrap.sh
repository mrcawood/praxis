#!/usr/bin/env bash
# Validate Praxis and ensure the pinned specify CLI is available.
# Does not create or modify project Spec Kit state.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib.sh
source "$HERE/lib.sh"
PRAXIS_ROOT="$(praxis_root)"
REPLACE_PIN=0
CHECK_ONLY=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --replace-pin) REPLACE_PIN=1; shift ;;
    --check-only) CHECK_ONLY=1; shift ;;
    -h|--help)
      echo "usage: bootstrap.sh [--check-only] [--replace-pin]"
      exit 0
      ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

PROJECT_DIR="$(pwd)"
before="$(snapshot_project "$PROJECT_DIR")"
pin="$(speckit_pin_version)"
tag="$(speckit_pin_tag)"
install_cmd="$(speckit_install_cmd)"

fail() {
  echo "bootstrap: FAIL: $*" >&2
  echo "Praxis: NOT READY"
  echo "Spec Kit CLI: NOT READY"
  echo "Project files changed: NO"
  exit 1
}

report_ready() {
  local after
  after="$(snapshot_project "$PROJECT_DIR")"
  if [[ "$before" != "$after" ]]; then
    echo "bootstrap: FAIL: current project files changed" >&2
    echo "Praxis: READY"
    echo "Spec Kit CLI: READY"
    echo "Project files changed: YES"
    exit 1
  fi
  echo "Praxis: READY"
  echo "Spec Kit CLI: READY"
  echo "Project files changed: NO"
}

bash "$HERE/validate.sh" || fail "Praxis tree validation failed"

ensure_local_bin_path
bin="$(specify_bin)"
if [[ -z "$bin" ]]; then
  if [[ "$CHECK_ONLY" -eq 1 ]]; then
    fail "specify CLI is not installed (pin $tag)"
  fi
  command -v uv >/dev/null 2>&1 || fail "uv is required to install specify ($install_cmd)"
  echo "bootstrap: installing specify $tag"
  # shellcheck disable=SC2086
  if ! $install_cmd; then
    fail "specify install failed ($install_cmd)"
  fi
  ensure_local_bin_path
  bin="$(specify_bin)"
  [[ -n "$bin" ]] || fail "specify not on PATH after install (try $HOME/.local/bin)"
fi

got="$(installed_specify_version || true)"
[[ -n "$got" ]] || fail "could not read specify version"
if [[ "$got" != "$pin" ]]; then
  if [[ "$REPLACE_PIN" -eq 1 && "$CHECK_ONLY" -eq 0 ]]; then
    echo "bootstrap: replacing specify $got with pin $pin"
    command -v uv >/dev/null 2>&1 || fail "uv is required for --replace-pin"
    if ! uv tool install specify-cli --force --from "git+https://github.com/github/spec-kit.git@${tag}"; then
      fail "specify replace-pin install failed"
    fi
    got="$(installed_specify_version || true)"
    [[ "$got" == "$pin" ]] || fail "specify version $got after replace-pin (want $pin)"
  else
    fail "specify version $got does not match pin $pin (re-run with --replace-pin to install $tag)"
  fi
fi

report_ready
