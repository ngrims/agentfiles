# memory

A minimal, zero-daemon Markdown memory plugin for **Antigravity** and **Claude Code**. Both share one `~/.memory/` store.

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
   - Antigravity: `agy plugin install ./plugins/memory` (inlines `rules/memory.md`). Install it natively, not via `agy plugin import claude`, or the rule loads twice.
   - Claude Code: `claude plugin marketplace add ngrims/agentfiles`, then `claude plugin install memory@agentfiles` (a `SessionStart` hook inlines `rules/memory.md`).
2. **Bootstrap `~/.memory/`** (Antigravity): run `~/.gemini/config/plugins/memory/scripts/dream.sh` once. It creates `chmod 700 ~/.memory/`, empty `PINNED.md` and `INDEX.md`, and a local-only `.git`, then exits with zero tokens. Claude Code: the hook creates `~/.memory/`, and the first `/memory:dream` creates the rest.
3. **Permissions** for live capture:
   - Antigravity: allow reads/writes to `~/.memory/**`, plus `rm`/`git` inside `~/.memory/` for unattended dreaming, unless already running with `allowNonWorkspaceAccess: true` + `toolPermission: "always-proceed"`.
   - Claude Code: unless running with `bypassPermissions`, add `"Read(~/.memory/**)"` and `"Edit(~/.memory/**)"` to `permissions.allow` in `~/.claude/settings.json` (`/memory:dream` still asks before `git`/`rm`). Also set `"autoMemoryEnabled": false` so Claude uses `~/.memory/` instead of its own per-project memory.
4. **Schedule nightly dreaming** (once per machine, by whichever harness installs first): if a `systemd --user` timer, `crontab` entry or `launchd` job already runs `dream.sh`, stop. Otherwise schedule `dream.sh --agent agy` or `dream.sh --agent claude` nightly (it skips quiet days). Use a path that survives plugin updates: `~/.gemini/config/plugins/memory/scripts/dream.sh`, Claude Code's marketplace clone (`~/.claude/plugins/marketplaces/agentfiles/plugins/memory/scripts/dream.sh`), or a clone of this repo. Extra flags pass straight to the agent (e.g. `dream.sh --agent agy --effort low`).

## Manual Usage

- **In chat**: `/dream` (Antigravity) or `/memory:dream` (Claude Code). Takes its own local pre/post git snapshots before modifying anything.
- **From shell**: `scripts/dream.sh [--agent agy|claude]` (add `--force` to run even if nothing changed)
- **Audit or roll back**: `git -C ~/.memory log -p -n 3`
