# common-memory

A plain Markdown memory plugin for **Antigravity** and **Claude Code** backed by a single `~/.memory/` directory.

- **Shared across harnesses**: Antigravity and Claude Code read and write the same `~/.memory/` store side by side, and either can run dreaming. Other harnesses can join too (see [Other Harnesses](#other-harnesses)).
- **Plain files, no daemon**: Markdown files plus two small bash scripts (`scripts/session-start.sh` and `scripts/dream.sh`) using standard shell tools and `git`. No background service, database, or runtime install.
- **Pinned context, on-demand files**: `PINNED.md` (short cross-cutting preferences and always-relevant one-liners) and `INDEX.md` (compact `[keywords](file.md)` links) are inlined into session context, while flat topic and project files are read only when relevant.
- **Append-only live capture**: During a session, the agent appends pinned notes to `PINNED.md` and topic notes to an existing file matching the fact's topic or to a daily `YYYY-MM-DD.md` log, without touching `INDEX.md`.
- **Nightly dreaming**: The dream skill folds daily logs and appended lines into flat `snake_case.md` files, curates `PINNED.md` (promoting cross-cutting items and moving topic notes or growing clusters into topic files), prunes stale or superseded files, splits files that mix topics, and rebuilds `INDEX.md` with recall keywords.
- **Local-only git history and quiet-day skips**: Every change is archived in a local `.git` repo inside `~/.memory/` (never pushed), failed `dream.sh` runs roll back to the pre-dream snapshot, and `dream.sh` exits silently with zero tokens on quiet days when there are no uncommitted notes or past daily logs to fold.

## Layout (`~/.memory/`, `chmod 700`)

```text
~/.memory/
├── .git/                # local-only history (no remote), archives daily logs & dream diffs
├── PINNED.md            # inlined into context, short preferences & always-relevant one-liners
├── INDEX.md             # inlined into context, relative [keywords](file.md) links
├── deploy_gotchas.md    # flat memory files (topics and projects live side by side)
├── sourdough_starter.md
└── 2026-12-12.md        # daily capture log, consolidated & removed after that day
```

## Setup (for you or your agent)

1. **Install the plugin**:
   - Antigravity: `agy plugin install https://github.com/ngrims/agentfiles/tree/main/plugins/common-memory` (inlines `rules/memory.md`).
   - Claude Code: `claude plugin marketplace add ngrims/agentfiles`, then `claude plugin install common-memory@agentfiles` (a `SessionStart` hook inlines `rules/memory.md`).
2. **Permissions and settings**:
   - Antigravity: allow reads/writes to `~/.memory/**`, plus `rm`/`git` inside `~/.memory/` for unattended dreaming, unless already running with `allowNonWorkspaceAccess: true` + `toolPermission: "always-proceed"`.
   - Claude Code: unless running with `bypassPermissions`, add `"Read(~/.memory/**)"` and `"Edit(~/.memory/**)"` to `permissions.allow` in `~/.claude/settings.json`. In the same file, setting `"autoMemoryEnabled": false` is recommended so Claude uses `~/.memory/` instead of its own per-project memory.
3. **Bootstrap** (if `~/.memory/.git` is missing): run `dream.sh --agent agy|claude` once. On an empty store it only creates the store, without calling the agent (with existing notes it also dreams once). `dream.sh` lives at `~/.gemini/config/plugins/common-memory/scripts/dream.sh` (Antigravity) or `~/.claude/plugins/marketplaces/agentfiles/plugins/common-memory/scripts/dream.sh` (Claude Code, or your clone if you added the marketplace from a directory).
4. **Schedule dreaming** (required, once per machine). Without it, append-only logs pile up and memory decays.
   - If a systemd timer, crontab or launchd job already runs `dream.sh`, skip this step.
   - Otherwise schedule `dream.sh --agent agy` (Antigravity) or `dream.sh --agent claude` (Claude Code) nightly from the step 3 path.
   - Schedulers have a minimal environment. Make sure `PATH` finds the agent (and `node` for npm installs), or point `AGENT_BIN` at it, and pass any login variables the agent needs. On macOS use a LaunchAgent rather than cron.

## Manual Usage

- **In chat**: ask the agent to dream. It takes its own local pre/post git snapshots before modifying anything.
- **From shell**: `dream.sh --agent agy|claude` from the step 3 path (add `--force` right after it to run even if no new memories were added)
- **Audit or roll back**: `git -C ~/.memory log -p -n 3`

## Other Harnesses

Because the plugin is plain Markdown plus two small bash scripts, other harnesses can share `~/.memory/`:

- **Recall and capture**: run `scripts/session-start.sh` in place with `bash` and inject its output at session start and after compaction (it prints `rules/memory.md` with `PINNED.md` and `INDEX.md` expanded).
- **Dreaming**: if Antigravity or Claude Code is already on the machine, let its scheduled dreaming cover the shared store. Otherwise, load `skills/dream/SKILL.md` in your harness and add your CLI to the `--agent` check and `dream()` in `scripts/dream.sh`, then schedule it as in step 4.
