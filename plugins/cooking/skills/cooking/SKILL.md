---
name: cooking
description: >-
  Run a lead + diverse-reviewer loop to convergence. Trigger when the user
  says "cook it", "let's cook", "cook this", or invokes /cooking.
---

# Cooking

- The session only coordinates. It starts a lead and stays free for the user. No pre-research.
- The lead owns the task. It decides if complexity/ambiguity warrants design first (decisions, not code) and adds workers (suitable models) at will.
- The lead adds a chair to run review. The chair adds three unspecialized reviewers on diverse big models, plus specialized reviewers if scope warrants.
- Reviewers judge correctness, beauty, simplicity, scope creep. They cross-verify findings before the chair reports to the lead.
- Review and revise any design, then implementation, to convergence.
- Keep everyone around for follow-ups.

## Harness

- Use a swarm if available, with a monitor.
- Otherwise use subagents, with read-only reviewers.
- If subagents cannot nest three deep, ask the user to raise the limit.
