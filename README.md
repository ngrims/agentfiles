# agentfiles

Personal plugins, rules, skills, and scripts for AI coding agents (Antigravity, and structured to expand cleanly to Claude Code / Cursor).

## Plugins

| Plugin | Path | What it does |
|---|---|---|
| **memory** | [plugins/memory](plugins/memory/README.md) | Flat `~/.memory/` store with an inlined trigger index, low-friction daily capture, local-git archiving, and nightly `/dream` consolidation & pruning. |

## Install (Antigravity CLI)

```bash
agy plugin validate ./plugins/memory
agy plugin install ./plugins/memory
./plugins/memory/scripts/init-memory.sh
```

See each plugin's `README.md` for optional setup (such as systemd timers).
