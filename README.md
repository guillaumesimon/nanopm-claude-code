# NanoPM for Claude Code and Codex

Connects Claude Code, and Codex, to your NanoPM brain, and makes the two moments that matter happen without relying on Claude to think of them.

- **When a session starts**, the briefing of your brain is put in Claude's context: who you are, active goals, open topics and commitments, latest decisions, and what has not been updated for a while.
- **Before Claude stops**, after five turns in a row without a write to the brain, it is asked once whether the session produced something worth keeping: a decision, a commitment, a lesson. It records it, or stops without a word.
- **In between**, Claude has the NanoPM tools: search, read, write, replace and confirm entries.

## Install

In Claude Code:

```
/plugin marketplace add guillaumesimon/nanopm-claude-code
/plugin install nanopm@nanopm
```

Claude Code then asks for two options:

- **NanoPM agent token.** In NanoPM, open Settings, then Agents, then Connect an agent. The token starts with `nb_` and is shown once. Claude Code keeps it in secure storage.
- **NanoPM address.** Leave the default.

To change them later: `/plugin`, then nanopm.

If you had connected Claude Code to NanoPM by hand before, remove that MCP server (`claude mcp remove nanopm`): the plugin brings its own.

## Codex

The same hooks work in Codex. NanoPM gives you one line on its connect screen (Settings, Agents, Connect an agent, Codex). It runs `codex/install.sh` from this repository, which:

- saves your token in `~/.nanopm/config`, readable by you only;
- downloads the three hooks to `~/.nanopm/hooks`;
- adds the NanoPM MCP server to `~/.codex/config.toml`, with its tools set to run without asking each time (remove the line `default_tools_approval_mode` to be asked);
- adds the hooks to `~/.codex/hooks.json`, beside the ones you already have.

The files it changes are copied first, with the ending `.before-nanopm`. Then open Codex, type `/hooks` and approve the three NanoPM hooks: Codex does not run a hook you have not reviewed.

To add the hooks by hand, point `SessionStart`, `PostToolUse` (matcher `mcp__nanopm__.*`) and `Stop` at `session-start.sh`, `wrote.sh` and `stop.sh` in `~/.nanopm/hooks`.

## What it sends

The plugin calls your NanoPM brain and nothing else. The session-start hook makes one request for the briefing, with your token. The stop hook makes no request: it counts turns in a file on your machine, in the plugin's data folder. No part of your conversation leaves Claude Code through the plugin.

## Options

| Environment variable | Default | What it does |
|---|---|---|
| `NANOPM_REMIND_EVERY` | `5` | Turns in a row without a write before Claude is asked what to record |
| `NANOPM_TOKEN`, `NANOPM_URL` | | Used by the hooks when the plugin's options are not set, as with `claude --plugin-dir` |

## How it works

| File | Role |
|---|---|
| `.mcp.json` | The NanoPM MCP server, with your token |
| `hooks/hooks.json` | Which script runs on which event |
| `scripts/session-start.sh` | `SessionStart`: fetches the briefing and prints it for Claude |
| `scripts/wrote.sh` | `PostToolUse` on NanoPM tools: a write starts the count of turns again |
| `scripts/stop.sh` | `Stop`: asks what to record when the count reaches the limit |

The hooks need `bash` and `curl`.
