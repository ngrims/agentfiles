---
name: dream
description: >-
  Consolidate, prune, and sharpen ~/.memory/ ("dreaming"): fold daily
  YYYY-MM-DD.md logs into memory files, curate ~/.memory/PINNED.md, delete
  obsolete memories, and rebuild ~/.memory/INDEX.md within limits. Use ONLY
  when the user explicitly asks to dream/consolidate memory or via /dream.
---

# Memory Dreaming (`~/.memory/`)

Consolidate and ruthlessly prune `~/.memory/` so active memory stays terse, accurate, and high-signal. Follow the inclusion bar in the pinned memory rule.

## Hard Boundaries

- **Touch ONLY `~/.memory/`.** Never edit files outside `~/.memory/` (never mutate symlinked config repos, `GEMINI.md`, or project repos).
- **Never run `git push`.** Local git commits inside `~/.memory/` are for local archiving only.
- **Never retain secrets.** Immediately redact any API keys, tokens, passwords, or private keys found in notes or `PINNED.md`, and **flag every redaction loudly** in your final report so the user can rotate credentials and scrub local git history.

## File Formats & Caps

Keep `~/.memory/` flat (no subdirectories):

- **`PINNED.md` (`<= 25` lines)**: Strictly cross-cutting preferences or vital one-liners not worth a separate file. Ultra-short plain bullets only, with no heading and no `@[...]` includes (it is inlined directly into system instructions):
  ```markdown
  - Always use /cooking for hairy problems.
  - All jokes at the expense of Swedes.
  ```
- **Memory files (`snake_case.md`, `<= 80` lines each)**: Lowercase `snake_case.md` (e.g. `deploy_gotchas.md`, `super_snake.md`):
  ```markdown
  # Short Title

  - Terse bullets (add inline `[YYYY-MM]` only on volatile facts).
  ```

## Procedure

1. **Snapshot before editing**: Ensure `~/.memory/.git`, `PINNED.md`, and `INDEX.md` exist (never climb into `$HOME/.git`), migrate legacy `PREFS.md` if `PINNED.md` is absent, and commit any uncommitted changes locally first so raw notes are archived before any edits or deletions:
   ```bash
   mkdir -p -m 700 ~/.memory && chmod 700 ~/.memory
   if [ -f ~/.memory/PREFS.md ] && [ ! -f ~/.memory/PINNED.md ]
   then
     mv ~/.memory/PREFS.md ~/.memory/PINNED.md
   fi
   [ -f ~/.memory/INDEX.md ] || : > ~/.memory/INDEX.md
   [ -f ~/.memory/PINNED.md ] || : > ~/.memory/PINNED.md
   [ -d ~/.memory/.git ] || git -C ~/.memory init -q -b main
   if [ -n "$(git -C ~/.memory status --porcelain)" ]
   then
     git -C ~/.memory add -A
     git -C ~/.memory -c user.name=dream -c user.email=dream@localhost -c core.hooksPath=/dev/null -c commit.gpgsign=false commit -q -m "pre-dream: $(date '+%F %H:%M')"
   fi
   ```
2. **Inventory `~/.memory/`**: Read `PINNED.md`, `INDEX.md`, all memory `*.md` files, and all daily `YYYY-MM-DD.md` files.
3. **Process daily logs (`YYYY-MM-DD.md`)**:
   - Extract only items passing the memory rule:
     - **Promote** cross-cutting preferences or vital one-liners not worth a separate file into `PINNED.md`.
     - Fold topic or project items into an existing memory file if one clearly fits, or create a concise `snake_case.md` file.
   - Delete processed `YYYY-MM-DD.md` files **strictly older than today** (local `date +%F`). Leave today's `YYYY-MM-DD.md` in place to avoid racing live sessions.
4. **Curate `~/.memory/PINNED.md`** (`<= 25` lines):
   - If a leftover `PREFS.md` exists alongside `PINNED.md`, fold its surviving bullets into `PINNED.md` and delete `PREFS.md`.
   - Keep strictly cross-cutting preferences or vital one-liners not worth a separate file.
   - **Graduate**: when 3 or more related bullets accumulate in `PINNED.md`, move them together into a new or existing `snake_case.md` topic file.
   - **Demote**: move items that fit an existing topic file, or narrow multi-detail topic/project notes, out of `PINNED.md` into a `snake_case.md` file (creating one if needed).
   - Consolidate appended lines (merge duplicates, resolve contradictions in favor of newer entries, strip `[YYYY-MM-DD, tool]` tags), tighten wording, and drop stale or superseded items to enforce the `<= 25`-line cap. Keep `PINNED.md` even if empty (never delete it).
5. **Consolidate and challenge every memory file**:
   - Consolidate appended lines in each file: merge duplicates, resolve contradictions in favor of newer entries, and strip live `[YYYY-MM-DD, tool]` tags once folded (keep `[YYYY-MM]` only on volatile facts).
   - Delete files that are superseded, stale, or only relevant to a completed task.
   - Only check whether a memory is now obvious in a repo or config when the memory **explicitly names a path**. Do not guess-delete or crawl unrelated repos.
   - Merge overlapping files, replace stale facts in place, and enforce the `<= 80`-line limit.
   - Deleting is fearless: local git preserves full history.
   - If a durable invariant clearly belongs in a versioned repo (`GEMINI.md`, `CLAUDE.md`, `AGENTS.md`, or a plugin), do not edit that repo. Note it in your final report.
6. **Rebuild `~/.memory/INDEX.md`** (`<= 100` lines):
   - One bullet per surviving memory file, **sorted alphabetically by filename**, using **relative links**:
     `- [2-5 dense trigger keywords](filename.md)`
   - **Exclude `INDEX.md`, `PINNED.md`, and any remaining `YYYY-MM-DD.md` daily logs** (`PINNED.md` is already inlined into system instructions).
   - Plain Markdown links `[...](...)` ONLY, **never `@[...]`** (which would inline the file into system instructions).
   - Verify every link in `INDEX.md` points to an existing memory file in `~/.memory/`, and no surviving memory file is missing from `INDEX.md`.
7. **Commit & report**: If `~/.memory/` changed, commit locally with `-m "dream: $(date +%F)"` (same `-c` flags as Step 1). Print a short bulleted summary of daily logs processed, `PINNED.md` changes (promotions, graduations, demotions, prunes), files updated/created/deleted, any secret redactions, and any suggested repo promotions.
