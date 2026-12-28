---
name: cooking
description: >-
  Run a lead + diverse-reviewer loop to convergence. Trigger when the user
  says "cook it", "let's cook" or "cook this".
---

# Cooking

- Start a separate lead (without pre-research) when the task is large enough to be worth keeping the session free for the user. Otherwise the session can lead directly.
- The lead owns the task. It decides if complexity or ambiguity warrants design first (decisions, not code) and adds workers on suitable models as needed.
- Default review is a chair plus three unspecialized reviewers on diverse models, plus specialists if scope warrants.
- Reviewers judge correctness, beauty, simplicity and scope creep. They cross-verify findings before the chair reports to the lead.
- Review and revise any design, then implementation, to convergence. Every fix, even a nit, gets a fresh review.
- Keep everyone around for follow-ups.
- Scale the cast and models down for small tasks or tight budgets (fewer reviewers, no chair or no separate lead).

## Harness

- Stay inside this harness, using only its own agents and models.
- Use a swarm if available, otherwise subagents with read-only reviewers.
- Let the harness deliver replies and completions. Never poll or use shell sleeps.
- If subagent nesting depth blocks the cast, flatten it or ask the user to raise the limit.
