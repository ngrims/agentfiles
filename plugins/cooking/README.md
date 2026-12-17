# cooking

A single-skill plugin: a lead and a review panel iterate on a task to convergence. Say *"cook it"* to start. The recipe is plain Markdown and adapts to any multi-agent harness.

## Setup

- Antigravity: `agy plugin install https://github.com/ngrims/agentfiles/tree/main/plugins/cooking`.
- Claude Code: `claude plugin marketplace add ngrims/agentfiles`, then `claude plugin install cooking@agentfiles`.
- Codex: ask Codex to install `plugins/cooking/skills/cooking` from `ngrims/agentfiles` with its built-in skill installer, then start a new session.
- OpenClaw: clone this repository, run `openclaw plugins install ./agentfiles/plugins/cooking --force`, then verify with `openclaw plugins inspect cooking`. OpenClaw recognizes it as a Claude-compatible skill bundle.

Cooking needs subagents nested three deep (`session > lead > chair > reviewers`). Claude Code supports that by default and exposes `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH`; configure the equivalent limit in other harnesses when needed. Reviewers may run sequentially when concurrency is limited.
