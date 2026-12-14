# memory

A minimal, zero-daemon Markdown memory plugin for **Antigravity** and **Claude Code**. Both harnesses share one `~/.memory/` store, so notes captured in one are recalled in the other.

1. **Append-only live capture**: Append cross-cutting preferences or vital one-liners to `~/.memory/PINNED.md` (always inlined into system instructions), and append topic/project knowledge to a clearly matching existing file or rough notes to `~/.memory/YYYY-MM-DD.md`, without touching `INDEX.md`.
2. **Ruthless nightly dreaming**: `/dream` folds daily logs and appended lines into flat memory files, curates `~/.memory/PINNED.md` (promoting cross-cutting items, moving topic/project notes and growing domain clusters into topic files), challenges every file's continued existence, rebuilds `~/.memory/INDEX.md`, and archives every change in a **local-only git repo** inside `~/.memory/`.

## Layout (`~/.memory/`, `chmod 700`)

```text
~/.memory/
├── .git/                # local-only history (no remote), archives daily logs & dream diffs
├── PINNED.md            # inlined into SI, short preferences & vital one-liners
├── INDEX.md             # inlined into SI, relative [keywords](file.md) links
├── deploy_gotchas.md    # flat memory files (topics and projects live side by side)
├── super_snake.md
└── 2026-12-12.md        # daily capture log, consolidated & removed after that day
```

## Setup (for you or your agent)

1. **Install the plugin**:
   - Antigravity: `agy plugin install ./plugins/memory` (inlines `rules/memory.md`).
   - Claude Code: `claude plugin marketplace add ngrims/agentfiles` (or a local checkout path), then `claude plugin install memory@agentfiles`. A `SessionStart` hook prints `rules/memory.md` with `PINNED.md` and `INDEX.md` expanded, on startup, resume, clear and compact.
2. **Bootstrap `~/.memory/`** before starting a new session: run `scripts/dream.sh` once (creates `chmod 700 ~/.memory/`, empty `PINNED.md` and `INDEX.md`, and local-only `.git`, then exits cleanly with zero tokens if empty).
3. **Permissions**: allow reads/writes to `~/.memory/**` for live capture, and `rm`/`git` inside `~/.memory/` for unattended headless dreaming.
   - Antigravity: unless already running with `allowNonWorkspaceAccess: true` + `toolPermission: "always-proceed"`.
   - Claude Code: unless running with `bypassPermissions`, add `~/.memory` to `permissions.additionalDirectories` in `~/.claude/settings.json`.
4. **Claude Code only**: set `"autoMemoryEnabled": false` in `~/.claude/settings.json` so Claude writes to `~/.memory/` instead of its own per-project memory.
5. **Schedule nightly dreaming** (optional): run `scripts/dream.sh` (from the installed Antigravity plugin or this repo) via `systemd --user` timer, `cron`, or `launchd`. Dreaming is done by Antigravity: the script runs headless `agy`, even when Claude Code shares the store. Extra flags pass straight to `agy` (e.g. `dream.sh --effort low`).

## Manual Usage

- **In chat**: `/dream` in Antigravity (takes its own local pre/post git snapshots before modifying anything). Claude Code only captures and recalls: it also lists the skill as `/memory:dream`, but leave dreaming to Antigravity.
- **From shell**: `scripts/dream.sh` (or `scripts/dream.sh --force` to run even if nothing changed)
- **Audit or roll back**: `git -C ~/.memory log -p -n 3`
