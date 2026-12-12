# memory

A minimal, zero-daemon Markdown memory plugin for AI coding agents built around two ideas:

1. **Low-friction live capture**: Record decisions taken and hard-won knowledge in a flat `~/.memory/` folder. If it clearly fits an existing file, update it; otherwise dump rough notes into `~/.memory/YYYY-MM-DD.md` without worrying about wording or index updates.
2. **Ruthless nightly dreaming**: A headless consolidation pass (`/dream`) folds daily logs into topic files, challenges every file's continued existence (deleting obsolete or now-obvious memories), rebuilds `~/.memory/INDEX.md`, and commits before/after in a **local-only git repo** inside `~/.memory/`.

## Layout (`~/.memory/`, `chmod 700`)

```text
~/.memory/
├── .git/              # local-only history (no remote) — archives daily logs & dream diffs
├── INDEX.md           # inlined into SI via rules/memory.md; plain [keywords](~/.memory/file.md) links
├── foo.md             # flat topic files (no projects/ vs topics/ split)
└── 2026-12-12.md      # daily capture log, consolidated & removed during dreaming
```

## Install (Antigravity CLI)

```bash
agy plugin validate --strict ./plugins/memory
agy plugin install ./plugins/memory
./plugins/memory/scripts/init-memory.sh
```

## Run Dreaming

- **In chat**: `/dream`
- **From shell** (with no-op skip if unchanged, plus pre/post local git commits):
  ```bash
  ~/.gemini/config/plugins/memory/scripts/dream.sh
  # or force a sweep even with no new edits:
  ~/.gemini/config/plugins/memory/scripts/dream.sh --force
  ```
- **Inspect or roll back dream changes**:
  ```bash
  git -C ~/.memory log -p -n 3
  ```

## Optional: Nightly `systemd --user` Timer

```bash
mkdir -p ~/.config/systemd/user
cp plugins/memory/examples/systemd/agent-dream.{service,timer} ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable --now agent-dream.timer
```
