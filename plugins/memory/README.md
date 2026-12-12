# memory

A minimal, zero-daemon Markdown memory plugin for AI coding agents built around two ideas:

1. **Low-friction live capture**: Record decisions taken and hard-won knowledge in a flat `~/.memory/` folder. If it clearly fits an existing file, update it; otherwise dump rough notes into `~/.memory/YYYY-MM-DD.md` without worrying about wording or index updates.
2. **Ruthless nightly dreaming**: A consolidation pass (`/dream`) folds daily logs into memory files, challenges every file's continued existence (deleting obsolete or now-obvious memories), rebuilds `~/.memory/INDEX.md`, and archives every change in a **local-only git repo** inside `~/.memory/`.

## Layout (`~/.memory/`, `chmod 700`)

```text
~/.memory/
├── .git/                # local-only history (no remote) — archives daily logs & dream diffs
├── INDEX.md             # inlined into SI via rules/memory.md; plain [keywords](~/.memory/file.md) links
├── deploy_gotchas.md    # flat memory files (topics and projects live side by side)
├── super_snake.md
└── 2026-12-12.md        # daily capture log, consolidated & removed during dreaming
```

## Setup (for you or your agent)

1. **Install the plugin** in your agent harness (e.g. `agy plugin install ./plugins/memory` for Antigravity, or link/copy `rules/memory.md` and `skills/dream/SKILL.md` for another harness).
2. **Initialize `~/.memory/`** as a private (`chmod 700`) local-only git repository (no remote) with an empty `INDEX.md`, a `.gitignore` for `.dream.lock` and `.last_dream`, local git `user.name`/`user.email`, and `core.hooksPath=/dev/null` (so global repo hooks don't interfere with local snapshots).
3. **Schedule nightly dreaming** (optional): run `scripts/dream.sh` nightly via your OS scheduler (`systemd --user` timer, `cron`, or `launchd`). It skips with zero tokens when nothing changed, snapshots raw notes in local git before running headless `/dream`, and commits the consolidated diff afterwards.

## Manual Usage

- **In chat**: `/dream`
- **From shell**: `scripts/dream.sh` (or `scripts/dream.sh --force` to run even if nothing changed)
- **Audit or roll back**: `git -C ~/.memory log -p -n 3`
