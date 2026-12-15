---
trigger: always_on
description: "Persistent ~/.memory/ workflow, pinned notes, and live memory index."
---

# Memory (`~/.memory/`)

Best-effort memory for what a future agent would otherwise get wrong or waste time rediscovering. Never store secrets or quickly derivable facts. Hard, unbreakable rules belong in `GEMINI.md`, `CLAUDE.md`, or `AGENTS.md`.

- **Recall**: Follow `## Pinned` and check `## Index` below before acting. Read any matching `~/.memory/` file(s) first, plus recent unindexed `YYYY-MM-DD.md` logs when relevant.
- **Pin**: Append a short bullet to `~/.memory/PINNED.md` for cross-cutting preferences or vital one-liners not worth a separate file, when asked or clearly deduced.
- **Log**: Append to a clearly matching existing `~/.memory/<topic>.md` file, or append rough notes to `~/.memory/YYYY-MM-DD.md` (optionally tagged `[YYYY-MM-DD, tool]`). Never edit `INDEX.md`.
- **When**: Before reporting a task done, log anything the user corrected, a preference or decision they stated, or a gotcha that cost you time. Dreaming prunes, so when unsure, append to the daily log.

## Pinned

@[Pinned](~/.memory/PINNED.md)

## Index

@[Memory Index](~/.memory/INDEX.md)
