---
name: dream
description: >-
  Consolidate, prune, and sharpen ~/.memory/ ("dreaming"): fold daily
  YYYY-MM-DD.md logs into memory files, delete obsolete memories, and rebuild
  ~/.memory/INDEX.md within token budgets. Use ONLY when the user explicitly
  asks to dream/consolidate memory or via /dream.
---

# Memory Dreaming (`~/.memory/`)

Consolidate and ruthlessly prune `~/.memory/` so active memory stays terse, accurate, and high-signal.

## Hard Boundaries

- **Touch ONLY `~/.memory/`.** Never edit files outside `~/.memory/` (do not modify symlinked config repos, `GEMINI.md`, or project repos).
- **Do not run `git commit` or `git push`.** Local git archiving is handled by `scripts/dream.sh` (or the user).
- **Never retain secrets.** Immediately redact any API keys, tokens, passwords, or private keys found in notes.

## Memory File Format

Keep `~/.memory/` flat — do not create `projects/` or `topics/` subdirectories. Name memory files in lowercase `snake_case.md` (e.g. `deploy_gotchas.md`, `super_snake.md`), using this structure:

```markdown
updated: YYYY-MM-DD

# Short Title

- Terse bullets of decisions taken (with brief "why") and hard-won gotchas or pointers.
```

Target **<= 80 lines** per file (hard cap **100 lines**). Keep `updated: YYYY-MM-DD` on line 1 whenever a file is created or materially edited.

## Procedure

1. **Inventory `~/.memory/`**: Read `INDEX.md`, all memory `*.md` files, and all daily `YYYY-MM-DD.md` files.
2. **Process daily logs (`YYYY-MM-DD.md`)**:
   - Extract only **decisions taken** and **hard-won knowledge** (skip transient debugging chatter and facts an agent can quickly derive from code, git history, or docs).
   - Fold each item into an existing file if it clearly fits, or create a concise `snake_case.md` file following the format above.
   - Delete every processed `YYYY-MM-DD.md` file (local git history archives them).
3. **Be critical of every file's continued existence**:
   - If a memory was only useful while a task or migration was in flight and that work has landed → **delete the file**.
   - If its content is now live and obvious in a repo, README, or config → **delete the file** (or shrink to a 1-line pointer only if the location is non-obvious).
   - Merge overlapping files, replace stale/superseded facts in place, and prune anything that no longer earns its tokens.
   - Deleting is fearless: local git in `~/.memory/` preserves full history.
4. **Tighten and check promotion boundaries**:
   - Enforce the per-file format and line limits above.
   - If a durable invariant clearly belongs in a versioned repo (`GEMINI.md`, `AGENTS.md`, or a plugin), do **not** edit that repo — note it briefly in your final summary for the user.
5. **Rebuild `~/.memory/INDEX.md`**:
   - Target **<= 80 lines** (hard cap **120 lines**).
   - One bullet per surviving memory file, **sorted alphabetically by filename**:
     `- [2-5 dense trigger keywords](~/.memory/filename.md)`
   - Use plain Markdown links `[...](...)` ONLY — **never `@[...]`** (which would inline the file into system instructions).
   - Verify every link in `INDEX.md` points to an existing file in `~/.memory/`, and every surviving memory file appears in `INDEX.md`.
6. **Report**: Print a short bulleted summary of daily logs processed, files updated/created/deleted, and any suggested Git promotions.
