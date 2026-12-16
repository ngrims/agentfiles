---
name: dream
description: >-
  Consolidate, prune, and sharpen ~/.memory/ ("dreaming"): fold daily
  YYYY-MM-DD.md logs into memory files, curate ~/.memory/PINNED.md, delete
  obsolete memories, and rebuild ~/.memory/INDEX.md within limits. Use ONLY
  when the user explicitly asks to dream or consolidate memory.
---

# Memory Dreaming (`~/.memory/`)

Consolidate and ruthlessly prune `~/.memory/` so active memory stays terse, accurate, self-explanatory, and high-signal. Follow the inclusion bar in the pinned memory rule.

## Hard Boundaries

- **Touch ONLY `~/.memory/`.** Never edit files outside `~/.memory/` (never mutate config repos, `GEMINI.md`, `CLAUDE.md`, or project repos).
- **Never run `git push`.** Local git commits inside `~/.memory/` are for local archiving only.
- **Never retain secrets.** Immediately redact any API keys, tokens, passwords, or private keys found in notes or `PINNED.md`, and **flag every redaction loudly** in your final report so the user can rotate credentials and scrub local git history.

## File Formats & Caps

Keep `~/.memory/` flat (no subdirectories):

- **`PINNED.md` (`<= 25` lines, `<= 2500` chars)**: Strictly cross-cutting preferences or vital one-liners not worth a separate file. Ultra-short, self-explanatory plain bullets only, with no heading and no `@[...]` includes (it is inlined directly into session context):
  ```markdown
  - Ask before deleting anything outside the repo.
  - Every code review joke must involve ducks.
  ```
- **Memory files (`snake_case.md`, `<= 80` lines each)**: Lowercase `snake_case.md` (e.g. `deploy_gotchas.md`, `sourdough_starter.md`):
  ```markdown
  # Short Title

  - Terse, self-explanatory bullets (add inline `[YYYY-MM]` only on volatile facts).
  ```

## Procedure

1. **Snapshot before editing**: Ensure `~/.memory/.git`, `PINNED.md`, and `INDEX.md` exist (never climb into `$HOME/.git`) and commit any uncommitted changes locally first so raw notes are archived before any edits or deletions:
   ```bash
   mkdir -p -m 700 ~/.memory && chmod 700 ~/.memory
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
     - Fold topic or project items into an existing memory file if one fits by topic, not by where it was captured, or create a concise `snake_case.md` file.
   - Delete processed `YYYY-MM-DD.md` files **strictly older than today** (local `date +%F`). Leave today's `YYYY-MM-DD.md` in place to avoid racing live sessions.
4. **Curate `~/.memory/PINNED.md`** (`<= 25` lines, `<= 2500` chars):
   - Keep strictly cross-cutting preferences or vital one-liners not worth a separate file.
   - **Move out**: demote topic/project-specific items, or growing clusters of domain notes that work better on demand, into a `snake_case.md` file (keep genuinely cross-cutting preferences pinned).
   - Consolidate appended lines (merge duplicates, resolve contradictions in favor of newer entries, strip `[YYYY-MM-DD, tool]` tags), tighten wording (each bullet still makes sense cold, see step 5), and drop stale or superseded items to enforce both caps. Keep `PINNED.md` even if empty (never delete it).
5. **Consolidate and challenge every memory file**:
   - Consolidate appended lines in each file: merge duplicates, resolve contradictions in favor of newer entries, and strip live `[YYYY-MM-DD, tool]` tags once folded (keep `[YYYY-MM]` only on volatile facts).
   - Delete files that are superseded, stale, or only relevant to a completed task.
   - Only check whether a memory is now obvious in a repo or config when the memory **explicitly names a path**. Do not guess-delete or crawl unrelated repos.
   - Merge overlapping files and replace stale facts in place. Split a file mixing unrelated topics: move each part into an existing file that fits, or into a new file if it holds several related bullets. Leave a lone stray bullet with no fitting file where it is. Rename a file whose name no longer fits its contents and update links in other files. Over 80 lines: prune first, then split by topic.
   - Tighten without losing meaning. Each bullet must make sense cold, to a reader not looking for it: what it applies to and why it matters (consequence or fix) unless obvious. When moving a bullet to another file, carry over any context its old file title supplied. Rewrite a cryptic bullet if its meaning is recoverable, else drop it. Future dreamers prune what they cannot understand.
   - Deleting is fearless: local git preserves full history.
   - If a durable invariant clearly belongs in a versioned repo (`GEMINI.md`, `CLAUDE.md`, `AGENTS.md`, or a plugin), do not edit that repo. Note it in your final report.
6. **Rebuild `~/.memory/INDEX.md`** (`<= 4000` chars):
   - One bullet per surviving memory file, **sorted alphabetically by filename**, using **relative links**:
     `- [recall keywords](filename.md)`
   - Write keywords for recall, not as a title. The reader sees only this line and must open the file for any fact inside. Re-derive them from the file's current contents. For each group of related facts, use words the reader has before knowing the answer: tool, host, command, distinctive error token (403, ECONNRESET), task. Skip words that fit any file (gotchas, notes, config). Keep each line `<= 150` chars. Needing more usually means the file mixes topics: split it once (step 5). If it still needs more, keep the likeliest keywords. Over 4000 chars: shorten the longest lines, then merge overlapping files or delete the least useful. The caps keep the hook's inlined rules, PINNED and INDEX under 9000 chars.
   - **Exclude `INDEX.md`, `PINNED.md`, and any remaining `YYYY-MM-DD.md` daily logs** (`PINNED.md` is already inlined into session context).
   - Plain Markdown links `[...](...)` ONLY, **never `@[...]`** (which Antigravity inlines into its rules).
   - Verify every link in `INDEX.md` points to an existing memory file in `~/.memory/`, and no surviving memory file is missing from `INDEX.md`.
7. **Commit & report**: If `~/.memory/` changed, commit locally with `-m "dream: $(date +%F)"` (same `-c` flags as Step 1). Print a short bulleted summary of daily logs processed, `PINNED.md` changes (promotions, demotions, prunes), files updated/created/deleted, any secret redactions, and any suggested repo promotions.
