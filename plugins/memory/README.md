# memory

A minimal, zero-daemon Markdown memory plugin for **Antigravity** and **Claude Code**, usable side by side. Both read and write the same `~/.memory/` store, so a note captured in one is recalled in the other, and either can dream. It is plain Markdown plus two small scripts, so other harnesses can join: for recall, run `scripts/session-start.sh` in place with bash and inject its output at session start and after compaction. For dreaming, leave it to Antigravity or Claude Code, or load `skills/dream/SKILL.md` and add your CLI to the `--agent` check and to `dream()` in `scripts/dream.sh`.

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
   - Antigravity: from a clone of this repo, `agy plugin install ./plugins/memory` (inlines `rules/memory.md`).
   - Claude Code: `claude plugin marketplace add ngrims/agentfiles`, then `claude plugin install memory@agentfiles` (a `SessionStart` hook inlines `rules/memory.md`).
2. **Permissions and settings**:
   - Antigravity: allow reads/writes to `~/.memory/**`, plus `rm`/`git` inside `~/.memory/` for unattended dreaming, unless already running with `allowNonWorkspaceAccess: true` + `toolPermission: "always-proceed"`.
   - Claude Code: unless running with `bypassPermissions`, add `"Read(~/.memory/**)"` and `"Edit(~/.memory/**)"` to `permissions.allow` in `~/.claude/settings.json`. In the same file, setting `"autoMemoryEnabled": false` is recommended so Claude uses `~/.memory/` instead of its own per-project memory.
3. **Bootstrap** (if `~/.memory/.git` is missing): run `dream.sh --agent agy|claude` once. On an empty store it only creates the store, without calling the agent (with existing notes it also dreams once). `dream.sh` lives at `~/.gemini/config/plugins/memory/scripts/dream.sh` (Antigravity) or `~/.claude/plugins/marketplaces/agentfiles/plugins/memory/scripts/dream.sh` (Claude Code, or your clone if you added the marketplace from a directory).
4. **Schedule dreaming** (optional but recommended, once per machine):
   - If a systemd timer, crontab or launchd job already runs `dream.sh`, stop.
   - Otherwise schedule `dream.sh --agent agy` (Antigravity) or `dream.sh --agent claude` (Claude Code) nightly from the step 3 path.
   - Schedulers have a minimal environment. Make sure `PATH` finds the agent (and `node` for npm installs), or point `AGENT_BIN` at it, and pass any login variables the agent needs. On macOS use a LaunchAgent rather than cron.

## Manual Usage

- **In chat**: `/dream` (Antigravity) or `/memory:dream` (Claude Code). Takes its own local pre/post git snapshots before modifying anything.
- **From shell**: `dream.sh --agent agy|claude` from the step 3 path (add `--force` right after it to run even if no new memories were added)
- **Audit or roll back**: `git -C ~/.memory log -p -n 3`
