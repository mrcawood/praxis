#!/usr/bin/env bash
# install-praxis-opencode.sh - Install Praxis OpenCode adapter
#
# This script installs the Praxis OpenCode adapter (skills and subagent profiles)
# to either global or workspace scope.
#
# Environment variables:
#   PRAXIS_INSTALL_SCOPE   "global" or "workspace" (default: global)
#   PRAXIS_SKIP_VALIDATION Set to "true" to skip post-install validation

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PRAXIS_ROOT="$(dirname "$SCRIPT_DIR")"
ADAPTER_DIR="$PRAXIS_ROOT/adapters/opencode"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_error() { echo -e "${RED}ERROR: $1${NC}" >&2; }
print_success() { echo -e "${GREEN}SUCCESS: $1${NC}"; }
print_warning() { echo -e "${YELLOW}WARNING: $1${NC}" >&2; }
print_info() { echo "INFO: $1"; }

# Validate adapter directory exists
if [ ! -d "$ADAPTER_DIR" ]; then
    print_error "Praxis OpenCode adapter not found at $ADAPTER_DIR"
    exit 1
fi

# Determine install scope
SCOPE="${PRAXIS_INSTALL_SCOPE:-global}"

if [ "$SCOPE" = "global" ]; then
    SKILLS_TARGET="$HOME/.config/opencode/skills"
    AGENTS_TARGET="$HOME/.config/opencode/agents"
    print_info "Installing to global scope"
elif [ "$SCOPE" = "workspace" ]; then
    SKILLS_TARGET=".opencode/skills"
    AGENTS_TARGET=".opencode/agents"
    print_info "Installing to workspace scope"
else
    print_error "Invalid scope '$SCOPE'. Use 'global' or 'workspace'"
    exit 1
fi

# Create target directories
print_info "Creating target directories..."
mkdir -p "$SKILLS_TARGET" "$AGENTS_TARGET"

# Copy skills
print_info "Installing Praxis skills to $SKILLS_TARGET..."
if ! cp -r "$ADAPTER_DIR/skills"/* "$SKILLS_TARGET/"; then
    print_error "Failed to copy skills to $SKILLS_TARGET"
    exit 1
fi

# Copy the praxis-run entry skill
print_info "Installing praxis-run entry skill to $SKILLS_TARGET..."
if ! mkdir -p "$SKILLS_TARGET/praxis-run" \
    || ! cp "$PRAXIS_ROOT/skills/praxis-run/SKILL.md" "$SKILLS_TARGET/praxis-run/SKILL.md"; then
    print_error "Failed to copy praxis-run to $SKILLS_TARGET"
    exit 1
fi

# Copy the praxis-init entry skill
print_info "Installing praxis-init entry skill to $SKILLS_TARGET..."
if ! mkdir -p "$SKILLS_TARGET/praxis-init" \
    || ! cp "$PRAXIS_ROOT/skills/praxis-init/SKILL.md" "$SKILLS_TARGET/praxis-init/SKILL.md"; then
    print_error "Failed to copy praxis-init to $SKILLS_TARGET"
    exit 1
fi

# Copy agents
print_info "Installing Praxis agents to $AGENTS_TARGET..."
if ! cp "$ADAPTER_DIR/agents"/* "$AGENTS_TARGET/"; then
    print_error "Failed to copy agents to $AGENTS_TARGET"
    exit 1
fi

print_success "Praxis OpenCode adapter installed ($SCOPE scope)"
print_info "Skills: $SKILLS_TARGET"
print_info "Agents: $AGENTS_TARGET"

# Validation
if [ "${PRAXIS_SKIP_VALIDATION:-false}" != "true" ]; then
    print_info "Running validation..."
    ROLES="supervisor coordinator worker reviewer planner git-operator join-verifier"

    # Check skills exist
    for role in $ROLES; do
        if [ ! -f "$SKILLS_TARGET/praxis-$role-role/SKILL.md" ]; then
            print_error "Skill not found: $SKILLS_TARGET/praxis-$role-role/SKILL.md"
            exit 1
        fi
    done
    if [ ! -f "$SKILLS_TARGET/praxis-run/SKILL.md" ]; then
        print_error "Entry skill not found: $SKILLS_TARGET/praxis-run/SKILL.md"
        exit 1
    fi
    if [ ! -f "$SKILLS_TARGET/praxis-init/SKILL.md" ]; then
        print_error "Entry skill not found: $SKILLS_TARGET/praxis-init/SKILL.md"
        exit 1
    fi

    # Check agents exist
    for role in $ROLES; do
        if [ ! -f "$AGENTS_TARGET/praxis-$role.md" ]; then
            print_error "Agent not found: $AGENTS_TARGET/praxis-$role.md"
            exit 1
        fi
    done

    # Skill directory names must match the skill name (OpenCode requirement)
    for role in $ROLES; do
        if ! grep -q "^name: praxis-$role-role\$" "$SKILLS_TARGET/praxis-$role-role/SKILL.md"; then
            print_error "Skill name mismatch in $SKILLS_TARGET/praxis-$role-role/SKILL.md (must be 'name: praxis-$role-role')"
            exit 1
        fi
    done
    if ! grep -q '^name: praxis-run$' "$SKILLS_TARGET/praxis-run/SKILL.md"; then
        print_error "Skill name mismatch in $SKILLS_TARGET/praxis-run/SKILL.md (must be 'name: praxis-run')"
        exit 1
    fi
    if ! grep -q '^name: praxis-init$' "$SKILLS_TARGET/praxis-init/SKILL.md"; then
        print_error "Skill name mismatch in $SKILLS_TARGET/praxis-init/SKILL.md (must be 'name: praxis-init')"
        exit 1
    fi

    print_success "Validation complete"
    print_info "All 7 role skills, 7 subagent profiles, and the praxis-run and praxis-init entry skills installed successfully"
fi

print_info "Restart your OpenCode session to use the new skills and agents"
print_info "Invoke roles via @praxis-<role> or the praxis-<role>-role skills; entries: praxis-run, praxis-init"
