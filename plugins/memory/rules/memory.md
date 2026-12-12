---
trigger: always_on
description: "Persistent ~/.memory/ workflow and live memory index."
---

# Memory (`~/.memory/`)

Store what a future agent would otherwise get wrong or waste time rediscovering. Never secrets or quickly derivable facts.

- **Recall**: Scan the index below (files in `~/.memory/`) and any unindexed `YYYY-MM-DD.md` logs when relevant.
- **Write**: Update a clearly matching file, else dump rough notes into `~/.memory/YYYY-MM-DD.md`. Do not edit `INDEX.md` directly.

---

@[Memory Index](~/.memory/INDEX.md)
