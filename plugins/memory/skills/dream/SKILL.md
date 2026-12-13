---
name: dream
description: >-
  Consolidate, prune, and sharpen ~/.memory/ ("dreaming"): fold daily
  YYYY-MM-DD.md logs into memory files, curate ~/.memory/PREFS.md, delete
  obsolete memories, and rebuild ~/.memory/INDEX.md within limits. Use ONLY
  when the user explicitly asks to dream/consolidate memory or via /dream.
---

# Memory Dreaming (`~/.memory/`)

Consolidate and ruthlessly prune `~/.memory/` so active memory stays terse, accurate, and high-signal. Follow the inclusion bar in the pinned memory rule.

## Hard Boundaries

- **Touch ONLY `~/.memory/`.** Never edit files outside `~/.memory/` (never mutate symlinked config repos, `GEMINI.md`, or project repos).
- **Never run `git push`.** Local git commits inside `~/.memory/` are for local archiving only.
- **Never retain secrets.** Immediately redact any API keys, tokens, passwords, or private keys found in notes or `PREFS.md`, and **flag every redaction loudly** in your final report so the user can rotate credentials and scrub local git history.

## File Formats & Caps

Keep `~/.memory/` flat (no subdirectories):

- **`PREFS.md` (`<= 25` lines)**: Strictly universal, cross-cutting user preferences (never project-, repo-, host-, or topic-specific). Ultra-short plain bullets only — no heading, no `@[...]` includes (it is inlined directly into system instructions):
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

1. **Snapshot before editing**: Ensure `~/.memory/.git`, `PREFS.md`, and `INDEX.md` exist (never climb into `$HOME/.git`) and commit any uncommitted changes locally first so raw notes are archived before any edits or deletions:
   ```bash
   mkdir -p -m 700 ~/.memory && chmod 700 ~/.memory
   [ -f ~/.memory/INDEX.md ] || : > ~/.memory/INDEX.md
   [ -f ~/.memory/PREFS.md ] || : > ~/.memory/PREFS.md
   [ -d ~/.memory/.git ] || git -C ~/.memory init -q -b main
   if [ -n "$(git -C ~/.memory status --porcelain)" ]; then
     git -C ~/.memory add -A
     git -C ~/.memory -c user.name=dream -c user.email=dream@localhost -c core.hooksPath=/dev/null -c commit.gpgsign=false commit -q -m "pre-dream: $(date '+%F %H:%M')"
   fi
   ```
2. **Inventory `~/.memory/`**: Read `PREFS.md`, `INDEX.md`, all memory `*.md` files, and all daily `YYYY-MM-DD.md` files.
3. **Process daily logs (`YYYY-MM-DD.md`)**:
   - Extract only items passing the memory rule:
     - **Promote** universal, cross-cutting user preferences into `PREFS.md`.
     - Fold topic/project-specific items into an existing memory file if it clearly fits, or create a concise `snake_case.md` file.
   - Delete processed `YYYY-MM-DD.md` files **strictly older than today** (local `date +%F`). Leave today's `YYYY-MM-DD.md` in place to avoid racing live sessions.
4. **Curate `~/.memory/PREFS.md`** (`<= 25` lines):
   - Keep **strictly universal** user preferences (habits, style, workflow defaults that apply across all work).
   - **Demote** any project-, repo-, host-, or topic-specific item out of `PREFS.md` into a matching `snake_case.md` memory file (creating one if needed).
   - Deduplicate, tighten wording, and drop stale or superseded items to enforce the `<= 25`-line cap. Keep `PREFS.md` even if empty (never delete it).
5. **Be critical of every memory file's continued existence**:
   - Delete files that are superseded, stale, or only relevant to a completed task.
   - Only check whether a memory is now obvious in a repo/config when the memory **explicitly names a path** — do not guess-delete or crawl unrelated repos.
   - Merge overlapping files, replace stale facts in place, and enforce the `<= 80`-line limit.
   - Deleting is fearless: local git preserves full history.
   - If a durable invariant clearly belongs in a versioned repo (`GEMINI.md`, `AGENTS.md`, or a plugin), do not edit that repo — note it in your final report.
6. **Rebuild `~/.memory/INDEX.md`** (`<= 100` lines):
   - One bullet per surviving memory file, **sorted alphabetically by filename**, using **relative links**:
     `- [2-5 dense trigger keywords](filename.md)`
   - **Exclude `INDEX.md`, `PREFS.md`, and any remaining `YYYY-MM-DD.md` daily logs** (`PREFS.md` is already inlined into system instructions).
   - Plain Markdown links `[...](...)` ONLY — **never `@[...]`** (which would inline the file into system instructions).
   - Verify every link in `INDEX.md` points to an existing memory file in `~/.memory/`, and no surviving memory file is missing from `INDEX.md`.
7. **Commit & report**: If `~/.memory/` changed, commit locally with `-m "dream: $(date +%F)"` (same `-c` flags as Step 1). Print a short bulleted summary of daily logs processed, `PREFS.md` changes (promotions/demotions/prunes), files updated/created/deleted, any secret redactions, and any suggested repo promotions.
