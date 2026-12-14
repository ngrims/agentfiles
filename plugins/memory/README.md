# memory

A minimal, zero-daemon Markdown memory plugin for **Antigravity** and **Claude Code**. Both harnesses share one `~/.memory/` store, so notes captured in one are recalled in the other.

1. **Append-only live capture**: Append cross-cutting preferences or vital one-liners to `~/.memory/PINNED.md` (always inlined into session context), and append topic/project knowledge to a clearly matching existing file or rough notes to `~/.memory/YYYY-MM-DD.md`, without touching `INDEX.md`.
2. **Ruthless nightly dreaming**: the dream skill folds daily logs and appended lines into flat memory files, curates `~/.memory/PINNED.md` (promoting cross-cutting items, moving topic/project notes and growing domain clusters into topic files), challenges every file's continued existence, rebuilds `~/.memory/INDEX.md`, and archives every change in a **local-only git repo** inside `~/.memory/`.

## Layout (`~/.memory/`, `chmod 700`)

```text
~/.memory/
├── .git/                # local-only history (no remote), archives daily logs & dream diffs
├── PINNED.md            # inlined into context, short preferences & vital one-liners
├── INDEX.md             # inlined into context, relative [keywords](file.md) links
├── deploy_gotchas.md    # flat memory files (topics and projects live side by side)
├── super_snake.md
└── 2026-12-12.md        # daily capture log, consolidated & removed after that day
```

## Setup (for you or your agent)

1. **Install the plugin**:
   - Antigravity: `agy plugin install ./plugins/memory` (inlines `rules/memory.md`).
   - Claude Code: `claude plugin marketplace add ngrims/agentfiles` (or a local checkout path), then `claude plugin install memory@agentfiles`. A `SessionStart` hook inlines `rules/memory.md`. The hook is declared in `.claude-plugin/plugin.json`, which Antigravity ignores.
2. **Bootstrap `~/.memory/`**: run `scripts/dream.sh` once from a clone of this repo or the installed Antigravity plugin (`~/.gemini/config/plugins/memory/scripts/dream.sh`). It creates `chmod 700 ~/.memory/`, empty `PINNED.md` and `INDEX.md`, and a local-only `.git`, then exits with zero tokens if empty. It needs no `agy` for this.
3. **Permissions** for live capture (reads/writes to `~/.memory/**`):
   - Antigravity: unless already running with `allowNonWorkspaceAccess: true` + `toolPermission: "always-proceed"`. Unattended dreaming also needs `rm`/`git` inside `~/.memory/`.
   - Claude Code: unless running with `bypassPermissions`, add to `~/.claude/settings.json`: `~/.memory` in `permissions.additionalDirectories`, and `"Read(~/.memory/**)"`, `"Edit(~/.memory/**)"` and `"Write(~/.memory/**)"` in `permissions.allow`. Also set `"autoMemoryEnabled": false` so Claude writes to `~/.memory/` instead of its own per-project memory.
4. **Schedule nightly dreaming** (optional): run `dream.sh` (stable path from step 2, not Claude's versioned plugin cache) via `systemd --user` timer, `cron`, or `launchd`. It runs headless `agy`, so unattended dreaming needs Antigravity. Extra flags pass straight to `agy` (e.g. `dream.sh --effort low`).

## Manual Usage

- **In chat**: `/dream` (Antigravity) or `/memory:dream` (Claude Code). Takes its own local pre/post git snapshots before modifying anything. With both harnesses on one store, pick one dreamer.
- **From shell**: `scripts/dream.sh` (or `scripts/dream.sh --force` to run even if nothing changed)
- **Audit or roll back**: `git -C ~/.memory log -p -n 3`
