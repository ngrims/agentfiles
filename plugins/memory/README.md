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
   - Antigravity: from a clone of this repo, `agy plugin install ./plugins/memory` (inlines `rules/memory.md`). Native install only, not `agy plugin import claude`.
   - Claude Code: `claude plugin marketplace add ngrims/agentfiles`, then `claude plugin install memory@agentfiles` (a `SessionStart` hook inlines `rules/memory.md`).
2. **Permissions and settings**:
   - Antigravity: allow reads/writes to `~/.memory/**`, plus `rm`/`git` inside `~/.memory/` for unattended dreaming, unless already running with `allowNonWorkspaceAccess: true` + `toolPermission: "always-proceed"`.
   - Claude Code: unless running with `bypassPermissions`, add `"Read(~/.memory/**)"` and `"Edit(~/.memory/**)"` to `permissions.allow` in `~/.claude/settings.json`. In the same file, setting `"autoMemoryEnabled": false` is recommended so Claude uses `~/.memory/` instead of its own per-project memory.
3. **Bootstrap** (if `~/.memory/.git` is missing): run `dream.sh --agent agy|claude` once. On an empty store it only creates the store, without calling the agent (with existing notes it also dreams once). `dream.sh` lives at `~/.gemini/config/plugins/memory/scripts/dream.sh` (Antigravity) or `~/.claude/plugins/marketplaces/agentfiles/plugins/memory/scripts/dream.sh` (Claude Code, or your clone if you added the marketplace from a directory).
4. **Schedule dreaming** (optional, once per machine):
   - If a systemd timer, crontab or launchd job already runs `dream.sh`, make sure that copy is current (its `--help` lists `--agent`, else update the plugin first). Then make sure the scheduled command passes `--agent agy` or `--agent claude` before any other flags, and if it sets `AGY_BIN`, rename it to `AGENT_BIN`. Then stop.
   - Otherwise schedule `dream.sh --agent agy` (Antigravity) or `dream.sh --agent claude` (Claude Code) nightly from the step 3 path. It skips quiet days. agy runs with `--mode auto` (step 2 permissions), claude with `bypassPermissions`. Unrecognized flags after `--agent X` go to the agent.
   - Schedulers have a minimal environment. Make sure `PATH` finds the agent (and `node` for npm installs), or point `AGENT_BIN` at it, and pass any login variables the agent needs. On macOS use a LaunchAgent rather than cron.

## Manual Usage

- **In chat**: `/dream` (Antigravity) or `/memory:dream` (Claude Code). Takes its own local pre/post git snapshots before modifying anything.
- **From shell**: `dream.sh --agent agy|claude` from the step 3 path (add `--force` to run even if nothing changed)
- **Audit or roll back**: `git -C ~/.memory log -p -n 3`
