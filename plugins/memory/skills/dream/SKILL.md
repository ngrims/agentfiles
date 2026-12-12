---
name: dream
description: >-
  Consolidate, prune, and sharpen ~/.memory/ ("dreaming"): fold daily
  YYYY-MM-DD.md logs into memory files, delete obsolete memories, and rebuild
  ~/.memory/INDEX.md within limits. Use ONLY when the user explicitly asks to
  dream/consolidate memory or via /dream.
---

# Memory Dreaming (`~/.memory/`)

Consolidate and ruthlessly prune `~/.memory/` so active memory stays terse, accurate, and high-signal. Follow the inclusion bar in the pinned memory rule.

## Hard Boundaries

- **Touch ONLY `~/.memory/`.** Never edit files outside `~/.memory/` (never mutate symlinked config repos, `GEMINI.md`, or project repos).
- **Never run `git push`.** Local git commits inside `~/.memory/` are for local archiving only.
- **Never retain secrets.** Immediately redact any API keys, tokens, passwords, or private keys found in notes, and **flag every redaction loudly** in your final report so the user can rotate credentials and scrub local git history.

## Memory File Format

Keep `~/.memory/` flat (no subdirectories). Name memory files in lowercase `snake_case.md` (e.g. `deploy_gotchas.md`, `super_snake.md`), **<= 80 lines** each:

```markdown
# Short Title

- Terse bullets (add inline `[YYYY-MM]` only on volatile facts).
```

## Procedure

1. **Snapshot before editing**: Ensure `~/.memory/.git` exists (never climb into `$HOME/.git`) and commit any uncommitted changes locally first so raw notes are archived before any edits or deletions:
   ```bash
   [ -d ~/.memory/.git ] || (mkdir -p -m 700 ~/.memory && git -C ~/.memory init -q -b main)
   if [ -n "$(git -C ~/.memory status --porcelain)" ]; then
     git -C ~/.memory add -A
     git -C ~/.memory -c user.name=dream -c user.email=dream@localhost -c core.hooksPath=/dev/null -c commit.gpgsign=false commit -q -m "pre-dream: $(date '+%F %H:%M')"
   fi
   ```
2. **Inventory `~/.memory/`**: Read `INDEX.md`, all memory `*.md` files, and all daily `YYYY-MM-DD.md` files.
3. **Process daily logs (`YYYY-MM-DD.md`)**:
   - Extract only items passing the memory rule; fold into an existing file if it clearly fits, or create a concise `snake_case.md` file.
   - Delete processed `YYYY-MM-DD.md` files **strictly older than today** (local `date +%F`). Leave today's `YYYY-MM-DD.md` in place to avoid racing live sessions.
4. **Be critical of every file's continued existence**:
   - Delete files that are superseded, stale, or only relevant to a completed task.
   - Only check whether a memory is now obvious in a repo/config when the memory **explicitly names a path** — do not guess-delete or crawl unrelated repos.
   - Merge overlapping files, replace stale facts in place, and enforce the `<= 80`-line limit.
   - Deleting is fearless: local git preserves full history.
   - If a durable invariant clearly belongs in a versioned repo (`GEMINI.md`, `AGENTS.md`, or a plugin), do not edit that repo — note it in your final report.
5. **Rebuild `~/.memory/INDEX.md`** (`<= 100` lines):
   - One bullet per surviving memory file, **sorted alphabetically by filename**, using **relative links**:
     `- [2-5 dense trigger keywords](filename.md)`
   - Plain Markdown links `[...](...)` ONLY — **never `@[...]`** (which would inline the file into system instructions).
   - Verify every link in `INDEX.md` points to an existing file in `~/.memory/`, and no surviving memory file is missing from `INDEX.md`.
6. **Commit & report**: If `~/.memory/` changed, commit locally with `-m "dream: $(date +%F)"` (same `-c` flags as Step 1). Print a short bulleted summary of daily logs processed, files updated/created/deleted, any secret redactions, and any suggested repo promotions.
