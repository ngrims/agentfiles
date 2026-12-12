#!/usr/bin/env bash
# Initialize a private, local-only git-backed ~/.memory/ store.

set -euo pipefail

MEMORY_DIR="${MEMORY_DIR:-$HOME/.memory}"

mkdir -p -m 700 "$MEMORY_DIR"
chmod 700 "$MEMORY_DIR"

if [ ! -f "$MEMORY_DIR/INDEX.md" ]; then
  : > "$MEMORY_DIR/INDEX.md"
fi

if [ ! -f "$MEMORY_DIR/.gitignore" ]; then
  cat > "$MEMORY_DIR/.gitignore" <<'EOF'
.dream.lock
.last_dream
EOF
fi

if [ ! -d "$MEMORY_DIR/.git" ]; then
  git -C "$MEMORY_DIR" init -q -b main
  git -C "$MEMORY_DIR" config user.name "agent-memory"
  git -C "$MEMORY_DIR" config user.email "agent-memory@local"
  git -C "$MEMORY_DIR" config core.hooksPath /dev/null
  git -C "$MEMORY_DIR" add INDEX.md .gitignore
  git -C "$MEMORY_DIR" commit -q -m "init: ~/.memory"
fi
