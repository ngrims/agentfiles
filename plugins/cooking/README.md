# cooking

A single-skill plugin: a lead and a review panel iterate on a task to convergence. Say *"cook it"* to start. The recipe is plain Markdown and adapts to any multi-agent harness.

## Setup

- Antigravity: `agy plugin install https://github.com/ngrims/agentfiles/tree/main/plugins/cooking`.
- Claude Code: `claude plugin marketplace add ngrims/agentfiles`, then `claude plugin install cooking@agentfiles`.
- Codex: ask Codex to install `plugins/cooking/skills/cooking` from `ngrims/agentfiles` with its built-in skill installer, then start a new session.
- OpenClaw: clone this repository, run `openclaw plugins install ./agentfiles/plugins/cooking`, then verify with `openclaw plugins inspect cooking`. Use `--force` only for an intentional reinstall after reviewing the source.

Cooking requires nested subagents; ensure the harness allows sufficient depth. Reviewers may run sequentially when concurrency is limited.
