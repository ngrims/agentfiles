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
2. **Permissions and settings** for live capture:
   - Antigravity: allow reads/writes to `~/.memory/**`, unless already running with `allowNonWorkspaceAccess: true` + `toolPermission: "always-proceed"`.
   - Claude Code: unless running with `bypassPermissions`, add `"Read(~/.memory/**)"` and `"Edit(~/.memory/**)"` to `permissions.allow` in `~/.claude/settings.json` (`/memory:dream` in chat still asks before `git`/`rm`). In the same file, set `"autoMemoryEnabled": false` so Claude uses `~/.memory/` instead of its own per-project memory.
3. **Schedule dreaming** (once per machine, so the second harness usually skips this):
   - If a systemd timer, crontab or launchd job already runs `dream.sh --agent ...`, stop. If it runs `dream.sh` without `--agent` (set up before 0.4.0), add `--agent agy` before any other flags.
   - Otherwise schedule `dream.sh --agent <this harness>` nightly. It skips quiet days. If `~/.memory/.git` does not exist yet, also run it once now: on a new store it only bootstraps (private `~/.memory/`, empty `PINNED.md` and `INDEX.md`, local-only `.git`) without calling the agent.
   - Path: `~/.gemini/config/plugins/memory/scripts/dream.sh` (Antigravity) or `~/.claude/plugins/marketplaces/agentfiles/plugins/memory/scripts/dream.sh` (Claude Code, or the local directory if the marketplace was added from one).
   - Schedulers run with a minimal `PATH`. Set `PATH` in the job so the agent (and `node`, for npm installs) is found, or set `AGENT_BIN` to its absolute path. On macOS prefer a launchd LaunchAgent over cron.
   - Unattended runs have full permissions: `--agent agy` uses `--mode auto`, `--agent claude` uses `bypassPermissions` (refused as root or where managed settings disable it).

## Manual Usage

- **In chat**: `/dream` (Antigravity) or `/memory:dream` (Claude Code). Takes its own local pre/post git snapshots before modifying anything.
- **From shell**: `scripts/dream.sh --agent agy|claude` (add `--force` to run even if nothing changed)
- **Audit or roll back**: `git -C ~/.memory log -p -n 3`
