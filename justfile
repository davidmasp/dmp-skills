# Claude Code only reads ~/.claude/skills, not ~/.agents/skills, so every
# recipe here runs twice: once on the configured target, once on Claude's.
claude_target := "~/.claude/skills"

default:
    @just --list

# Check out submodules that are not initialized yet (fresh clones); leaves initialized ones at their current commit
init:
    #!/usr/bin/env bash
    set -euo pipefail
    missing=$(git submodule status | awk '/^-/ {print $2}')
    if [ -z "$missing" ]; then
        echo "All submodules already initialized."
        exit 0
    fi
    git submodule update --init --recursive -- $missing

# Link enabled skills into the configured target and into Claude Code (extra args, e.g. --machine fht, go to both runs)
install *args: init
    uv run dmp-skills install {{args}}
    uv run dmp-skills install --target {{claude_target}} {{args}}

# Remove symlinks into this repo that no enabled skill expects, in both targets (try --dry-run first)
prune *args:
    uv run dmp-skills prune {{args}}
    uv run dmp-skills prune --target {{claude_target}} {{args}}

# Prune stale links, then install, in both targets
sync *args: (prune args) (install args)

# Run the tests and validate enabled skills
check:
    uv run python -m unittest discover -s tests
    uv run dmp-skills validate
