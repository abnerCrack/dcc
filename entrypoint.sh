#!/bin/bash
set -e

# Start cron daemon (root, for daily claude-code update)
cron

# Run Claude Code as non-root user (required by --dangerously-skip-permissions)
exec gosu node claude --dangerously-skip-permissions "$@"
