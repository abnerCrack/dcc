# dcc — Docker Claude Code

`--dangerously-skip-permissions` is fast, but dangerous. You have to babysit the terminal because one wrong move and Claude could `rm -rf` your home directory, leak your SSH keys, or rewrite your shell config.

**dcc** fixes this: run Claude Code with full autonomy inside a Docker container. Claude gets `--dangerously-skip-permissions` speed, you get container isolation safety. No babysitting required.

```
Host machine                    Docker container
┌──────────────────┐           ┌──────────────────────┐
│                  │           │                      │
│  ~/.claude ──────┼──mount──▶ │  /home/node/.claude  │
│  ~/ClaudeCode ───┼──mount──▶ │  /workspace          │
│                  │           │                      │
│  Your system     │    🔒     │  claude --dangerously │
│  is untouched    │           │  -skip-permissions   │
│                  │           │                      │
└──────────────────┘           └──────────────────────┘
```

## The Problem

| Approach | Speed | Safety |
|----------|-------|--------|
| Normal Claude Code | Slow — approve every action | Safe |
| `--dangerously-skip-permissions` | Fast — fully autonomous | **Dangerous** — full system access |
| **dcc** | Fast — fully autonomous | **Safe** — containerized |

With `--dangerously-skip-permissions` on bare metal, Claude can:
- Delete or overwrite any file on your system
- Read your SSH keys, credentials, `.env` files
- Install packages, modify system config
- Run arbitrary network requests

With **dcc**, Claude has the same power — but only inside a disposable container. Your host machine is read-only or untouched.

## Install

```bash
git clone git@github.com:abnerCrack/dcc.git ~/.dcc
cd ~/.dcc
./install.sh
```

## Setup

Add your Anthropic credentials:

```bash
# Option A: API key
echo 'ANTHROPIC_API_KEY=sk-ant-...' > ~/.dcc/.env

# Option B: OAuth token (Claude Pro/Max subscription)
echo 'CLAUDE_CODE_OAUTH_TOKEN=...' > ~/.dcc/.env
```

Build the Docker image:

```bash
dcc build
```

## Usage

```bash
dcc                        # interactive session in ~/ClaudeCode
dcc /path/to/project       # work on a specific project
dcc -p "write a web scraper"  # one-shot prompt
dcc --resume               # resume last session
dcc build                  # rebuild image (picks up latest Claude Code)
```

All arguments after `dcc` are forwarded directly to `claude`.

## What Gets Shared

| Host Path | Container Path | Mode | Purpose |
|-----------|---------------|------|---------|
| `~/.claude/` | `/home/node/.claude/` | read-write | Settings, skills, plugins, history |
| `~/.claude.json` | `/home/node/.claude.json` | read-write | Session state |
| `~/ClaudeCode/` | `/workspace/` | read-write | Working directory |

Your project files in `~/ClaudeCode` are the only writable host data exposed. Everything else on your system is invisible to the container.

## Auto-Update

The container runs a daily cron job (3:00 AM) to update Claude Code CLI:

```
npm install -g @anthropic-ai/claude-code
```

This keeps Claude Code current during long-running sessions. For a fresh version, just rebuild:

```bash
dcc build
```

## How It Works

1. `dcc` reads auth from `~/.dcc/.env`
2. Starts a Docker container from the `dcc:latest` image
3. Mounts your Claude config (`~/.claude`) for skills, plugins, and settings
4. Mounts your workspace (`~/ClaudeCode`) as the working directory
5. Launches `claude --dangerously-skip-permissions` as a non-root user
6. Container is ephemeral (`--rm`) — destroyed on exit, no residue

## Requirements

- Docker
- Anthropic API key or Claude Pro/Max OAuth token

## License

MIT
