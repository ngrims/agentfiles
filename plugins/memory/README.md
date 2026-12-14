# memory

A minimal, zero-daemon Markdown memory plugin built natively for **Antigravity** (the `~/.memory/` convention and `/dream` skill are plain Markdown and adapt easily to other harnesses).

1. **Append-only live capture**: Append cross-cutting preferences or vital one-liners to `~/.memory/PINNED.md` (always inlined into system instructions), and append topic/project knowledge to a clearly matching existing file or rough notes to `~/.memory/YYYY-MM-DD.md`, without touching `INDEX.md`.
2. **Ruthless nightly dreaming**: `/dream` folds daily logs and appended lines into flat memory files, curates `~/.memory/PINNED.md` (promoting cross-cutting items, moving topic/project notes and growing domain clusters into topic files), challenges every file's continued existence, rebuilds `~/.memory/INDEX.md`, and archives every change in a **local-only git repo** inside `~/.memory/`.

## Layout (`~/.memory/`, `chmod 700`)

```text
~/.memory/
├── .git/                # local-only history (no remote), archives daily logs & dream diffs
├── PINNED.md            # inlined into SI via rules/memory.md, short preferences & vital one-liners
├── INDEX.md             # inlined into SI via rules/memory.md, relative [keywords](file.md) links
├── deploy_gotchas.md    # flat memory files (topics and projects live side by side)
├── super_snake.md
└── 2026-12-12.md        # daily capture log, consolidated & removed after that day
```

## Setup (for you or your agent)

1. **Install the plugin** in Antigravity: `agy plugin install ./plugins/memory`.
2. **Bootstrap `~/.memory/`** before starting a new session: run `~/.gemini/config/plugins/memory/scripts/dream.sh` once (creates `chmod 700 ~/.memory/`, empty `PINNED.md` and `INDEX.md`, and local-only `.git`, then exits cleanly with zero tokens if empty).
3. **Permissions** (unless already running with `allowNonWorkspaceAccess: true` + `toolPermission: "always-proceed"`): allow non-workspace reads/writes to `~/.memory/**` for live capture, and allow `rm`/`git` inside `~/.memory/` for unattended headless dreaming.
4. **Schedule nightly dreaming** (optional): run `~/.gemini/config/plugins/memory/scripts/dream.sh` (or this repo's `scripts/dream.sh`) via `systemd --user` timer, `cron`, or `launchd`. Extra flags pass straight to `agy` (e.g. `dream.sh --effort low`).

## Manual Usage

- **In chat**: `/dream` (takes its own local pre/post git snapshots before modifying anything)
- **From shell**: `scripts/dream.sh` (or `scripts/dream.sh --force` to run even if nothing changed)
- **Audit or roll back**: `git -C ~/.memory log -p -n 3`
