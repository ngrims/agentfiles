---
name: cooking
description: >-
  Run a lead + diverse-reviewer coding swarm to convergence. Trigger when the
  user says "cook it", "let's cook", "cook this", or invokes /cooking.
---

# Cooking

Load the swarm coordinator skill (`~/.gemini/antigravity-cli/builtin/skills/native_swarm/SKILL.md` and `swarm_pane` if available), then run the swarm with `swarm`, `post_message`, `read_board`, and `swarm_wait` using this recipe:

- Start swarm with lead, monitor and three unspecialized reviewers (diverse big models).
- No coordinator pre-research.
- Lead spawns workers (suitable models), delegates at will.
- Lead decides if complexity/ambiguity warrants design first (decisions, not code).
- Reviewers judge correctness, beauty, simplicity, scope creep. Cross-verify findings before reporting to lead.
- Review and revise any design, then implementation, to convergence.
- Keep swarm around.
