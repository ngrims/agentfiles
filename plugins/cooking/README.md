# cooking

A single-skill plugin: a lead and a review panel iterate on a task to convergence. Say *"cook it"* to start. The recipe is plain Markdown and adapts to any multi-agent harness.

## Setup

- Antigravity: `agy plugin install https://github.com/ngrims/agentfiles/tree/main/plugins/cooking`.
- Claude Code: `claude plugin marketplace add ngrims/agentfiles`, then `claude plugin install cooking@agentfiles`.

On Claude Code, cooking needs subagents nested three deep. That is the default, and `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH` sets the limit.
