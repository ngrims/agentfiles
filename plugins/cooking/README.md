# cooking

A single-skill plugin: a lead owns the task while a chair runs three reviewers on diverse models, revising to convergence. Say *"cook it"* to start. Uses a swarm where the harness has one, otherwise subagents. The recipe is plain Markdown and adapts to any multi-agent harness.

## Setup

- Antigravity: from a clone of this repo, `agy plugin install ./plugins/cooking`.
- Claude Code: `claude plugin marketplace add ngrims/agentfiles`, then `claude plugin install cooking@agentfiles`.

On Claude Code, cooking needs subagents nested three deep (session, lead, chair, reviewers). That is the default, and `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH` sets the limit.
