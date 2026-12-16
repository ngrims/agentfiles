---
name: dream
description: >-
  Consolidate, prune, and sharpen ~/.memory/ ("dreaming"): fold daily
  YYYY-MM-DD.md logs into memory files, curate ~/.memory/PINNED.md, delete
  obsolete memories, and rebuild ~/.memory/INDEX.md within limits. Use ONLY
  when the user explicitly asks to dream or consolidate memory.
---

# Memory Dreaming (`~/.memory/`)

Consolidate and prune `~/.memory/` so active memory stays terse, accurate, self-explanatory, and high-signal. Follow the inclusion bar in the pinned memory rule.

## Hard Boundaries

- **Touch ONLY `~/.memory/`.** Never edit files outside `~/.memory/` (`GEMINI.md`, `CLAUDE.md`, `AGENTS.md`, config repos, or project repos).
- **Never run `git push`.** Local git commits inside `~/.memory/` are for archiving only.
- **Never retain secrets.** Redact any API keys, tokens, passwords, or private keys found in notes or `PINNED.md`, and **flag every redaction loudly** in the final report so the user can rotate credentials and scrub local git history.

## File Formats & Caps

Keep `~/.memory/` flat (no subdirectories):

- **`PINNED.md` (`<= 25` lines, `<= 2500` chars)**: Cross-cutting preferences or always-relevant one-liners. Ultra-short, self-explanatory plain bullets only, no heading, no `@[...]` includes (inlined into session context):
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

1. **Snapshot before editing**: Ensure `~/.memory/` (`chmod 700`), `INDEX.md`, `PINNED.md`, and `~/.memory/.git` (branch `main`) exist before running git so it cannot climb into `$HOME/.git`. If dirty, commit everything locally as `pre-dream: YYYY-MM-DD HH:MM` with local author `dream <dream@localhost>`, `core.hooksPath=/dev/null`, and `commit.gpgsign=false`.
2. **Inventory**: Read `PINNED.md`, `INDEX.md`, all memory `*.md` files, and all daily `YYYY-MM-DD.md` files.
3. **Process daily logs (`YYYY-MM-DD.md`)**:
   - Extract items passing the memory rule: promote cross-cutting preferences or always-relevant one-liners to `PINNED.md`, and fold topic or project items into an existing file that fits by topic (not where captured) or a new `snake_case.md` file.
   - Delete processed `YYYY-MM-DD.md` files strictly older than today (local `date +%F`). Leave today's file in place to avoid racing live sessions.
4. **Scan conversation transcripts (only when conversation directories and `since` are passed)**:
   - Treat conversation directories as read-only. Find primary `.jsonl` transcripts with mtime `>= since`, skipping `*_full.jsonl`, `chunks/`, `subagents/`, and any dreaming sessions.
   - Inspect the JSONL schema first and filter entries with timestamp `>= since` via `jq` or `python3`. Keep human prompts and assistant replies, and drop tool requests, tool results, thinking frames, and progress frames.
   - Extract only durable items passing the memory rule, promoting always-relevant one-liners to `PINNED.md` and folding topic items into a fitting existing or new `snake_case.md` file.
5. **Curate `PINNED.md`** (`<= 25` lines, `<= 2500` chars):
   - Keep only cross-cutting preferences or always-relevant one-liners. Move topic/project items or growing domain clusters into a `snake_case.md` file.
   - Merge duplicates, resolve contradictions in favor of newer entries, strip `[YYYY-MM-DD, tool]` tags, tighten wording (must make sense cold, see step 6), and prune stale items to stay under both caps. Keep `PINNED.md` even if empty.
6. **Consolidate and challenge every memory file**:
   - Merge appended lines and duplicates, resolve contradictions in favor of newer entries, and strip live `[YYYY-MM-DD, tool]` tags (keep `[YYYY-MM]` only on volatile facts).
   - Delete superseded, stale, or completed-task files (local git keeps full history). Only check whether a memory is now obvious in a repo or config when it explicitly names a path, never crawl unrelated repos.
   - Merge overlapping files, replace stale facts in place, and rename files whose names no longer fit (updating links). Split files mixing unrelated topics into fitting existing files, or a new file if several bullets belong together (leave a lone stray bullet where it is). Over 80 lines: prune first, then split by topic.
   - Keep every bullet self-explanatory cold: state what it applies to and why it matters (consequence or fix) unless obvious. Carry over any context lost when moving a bullet from its old file. Rewrite cryptic bullets if recoverable, else drop them.
   - If a durable invariant belongs in a versioned repo (`GEMINI.md`, `CLAUDE.md`, `AGENTS.md`, or a plugin), note it in the final report without editing that repo.
7. **Rebuild `INDEX.md`** (`<= 4000` chars):
   - One bullet per surviving memory file, sorted alphabetically by filename, using plain relative Markdown links (`- [recall keywords](filename.md)`), **never `@[...]`** (which Antigravity inlines into rules).
   - Exclude `INDEX.md`, `PINNED.md`, and any remaining `YYYY-MM-DD.md` daily logs. Every link must match an existing memory file 1:1.
   - Write keywords for recall, not as a title: the reader sees only this line and must open the file for any fact inside. Re-derive them from current contents using words a reader has before knowing the answer (tool, host, command, distinctive error token like `403` or `ECONNRESET`, task), skipping generic words (`gotchas`, `notes`, `config`). Keep each line `<= 150` chars. Needing more usually means the file mixes topics: split it once (step 6), else keep the likeliest keywords. Over 4000 chars: shorten the longest lines, then merge or drop the least useful files. (Caps keep inlined rules, `PINNED.md`, and `INDEX.md` under 9000 chars.)
8. **Commit and report**: If `~/.memory/` changed, commit locally as `dream: YYYY-MM-DD` using the same local author and git config flags as Step 1. Report a short bulleted summary of daily logs processed, transcripts scanned (if any), `PINNED.md` changes, files updated/created/deleted, any secret redactions, and any suggested repo promotions.
