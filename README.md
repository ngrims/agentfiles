# agentfiles

Minimal, zero-daemon plugins, rules, and skills for AI coding agents. Harness support varies per plugin (see each plugin's `README.md`).

## Plugins

| Plugin | Targets | Summary |
|---|---|---|
| [cooking](plugins/cooking/README.md) | Antigravity *(Markdown recipe adaptable elsewhere)* | Single-skill swarm recipe: lead, monitor, and three diverse unspecialized reviewers iterating to convergence. |
| [memory](plugins/memory/README.md) | Antigravity, Claude Code | Flat `~/.memory/` store with inlined pinned notes & index, append-only capture, local-git archiving, and `/dream` consolidation (nightly via Antigravity). |

## Setup

Point your agent at a plugin's `README.md` (or follow its steps directly). Claude Code: `claude plugin marketplace add ngrims/agentfiles`, then `claude plugin install <name>@agentfiles` for plugins that target it.
