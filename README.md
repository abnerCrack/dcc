# dcc — Docker Claude Code

[English](#english) | [中文](#中文)

---

<a id="english"></a>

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

One-liner:

```bash
curl -fsSL https://raw.githubusercontent.com/abnerCrack/dcc/main/install.sh | bash
```

Or clone:

```bash
git clone https://github.com/abnerCrack/dcc.git ~/.dcc && ~/.dcc/install.sh
```

Then add credentials:

```bash
# Option A: API key
echo 'ANTHROPIC_API_KEY=sk-ant-...' > ~/.dcc/.env

# Option B: OAuth token (Claude Pro/Max subscription)
echo 'CLAUDE_CODE_OAUTH_TOKEN=...' > ~/.dcc/.env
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

---

<a id="中文"></a>

## 中文

`--dangerously-skip-permissions` 很快，但很危险。你必须一直盯着终端，因为 Claude 一个操作失误就可能 `rm -rf` 你的主目录、泄露 SSH 密钥、或者改写你的 shell 配置。

**dcc** 解决了这个问题：在 Docker 容器里运行 Claude Code，获得完全自主的速度，同时由容器隔离保障安全。不用再盯着屏幕了。

## 痛点

| 方式 | 速度 | 安全性 |
|------|------|--------|
| 普通 Claude Code | 慢 — 每个操作都要手动确认 | 安全 |
| `--dangerously-skip-permissions` | 快 — 完全自主 | **危险** — 完整系统访问权限 |
| **dcc** | 快 — 完全自主 | **安全** — 容器隔离 |

在裸机上使用 `--dangerously-skip-permissions`，Claude 可以：
- 删除或覆盖你系统上的任何文件
- 读取 SSH 密钥、凭据、`.env` 文件
- 安装软件包、修改系统配置
- 执行任意网络请求

使用 **dcc**，Claude 拥有同样的能力 — 但仅限在一个用完即弃的容器内。你的宿主机不受影响。

## 安装

一行命令：

```bash
curl -fsSL https://raw.githubusercontent.com/abnerCrack/dcc/main/install.sh | bash
```

或者 clone：

```bash
git clone https://github.com/abnerCrack/dcc.git ~/.dcc && ~/.dcc/install.sh
```

然后添加认证凭据：

```bash
# 方式 A：API 密钥
echo 'ANTHROPIC_API_KEY=sk-ant-...' > ~/.dcc/.env

# 方式 B：OAuth 令牌（Claude Pro/Max 订阅）
echo 'CLAUDE_CODE_OAUTH_TOKEN=...' > ~/.dcc/.env
```

## 使用方法

```bash
dcc                           # 在 ~/ClaudeCode 中启动交互式会话
dcc /path/to/project          # 指定项目目录
dcc -p "写一个爬虫"             # 单次执行
dcc --resume                  # 恢复上次会话
dcc build                     # 重建镜像（获取最新 Claude Code）
```

`dcc` 后面的所有参数会直接传递给 `claude`。

## 共享内容

| 宿主机路径 | 容器路径 | 模式 | 用途 |
|-----------|---------|------|------|
| `~/.claude/` | `/home/node/.claude/` | 读写 | 设置、技能、插件、历史记录 |
| `~/.claude.json` | `/home/node/.claude.json` | 读写 | 会话状态 |
| `~/ClaudeCode/` | `/workspace/` | 读写 | 工作目录 |

`~/ClaudeCode` 中的项目文件是唯一暴露给容器的可写宿主机数据。系统上的其他内容对容器不可见。

## 自动更新

容器内运行每日定时任务（凌晨 3:00）更新 Claude Code CLI：

```
npm install -g @anthropic-ai/claude-code
```

长时间运行的会话中会自动保持最新。也可以手动重建镜像获取最新版本：

```bash
dcc build
```

## 工作原理

1. `dcc` 从 `~/.dcc/.env` 读取认证信息
2. 启动 `dcc:latest` Docker 容器
3. 挂载 Claude 配置（`~/.claude`），共享技能、插件和设置
4. 挂载工作目录（`~/ClaudeCode`）
5. 以非 root 用户启动 `claude --dangerously-skip-permissions`
6. 容器为临时容器（`--rm`）— 退出即销毁，不留残余

## 系统要求

- Docker
- Anthropic API 密钥 或 Claude Pro/Max OAuth 令牌

## License

MIT
