---
trigger: always_on
description: "Persistent ~/.memory/ workflow and live memory index."
---

# Memory (`~/.memory/`)

Flat store of **decisions taken** and **hard-won knowledge** (never store secrets/tokens or facts quickly derivable from code, git, or docs).

- **Recall**: Scan the index below and read matching files on demand. For recent work not already in this chat or the index, check today's/yesterday's `~/.memory/YYYY-MM-DD.md` if present.
- **Write**: Update an existing file only if it clearly fits; otherwise dump rough notes into `~/.memory/YYYY-MM-DD.md`. Don't fuss over wording or edit `INDEX.md` during live sessions — nightly dreaming consolidates, prunes, and maintains `INDEX.md`.

---

@[Memory Index](~/.memory/INDEX.md)
