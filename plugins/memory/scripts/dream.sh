#!/usr/bin/env bash
# Nightly (or manual) memory consolidation ("dreaming") for ~/.memory/.
#
# Usage:
#   dream.sh [--force]
#
# Environment overrides:
#   MEMORY_DIR      Default: $HOME/.memory
#   AGY_BIN         Default: agy on PATH, else $HOME/.local/bin/agy
#   DREAM_TIMEOUT   Default: 5m
#   DREAM_EFFORT    Default: medium
#   DREAM_MODEL     Optional model override passed to agy --model

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MEMORY_DIR="${MEMORY_DIR:-$HOME/.memory}"
DREAM_TIMEOUT="${DREAM_TIMEOUT:-5m}"
DREAM_EFFORT="${DREAM_EFFORT:-medium}"
FORCE=0

for arg in "$@"; do
  case "$arg" in
    --force) FORCE=1 ;;
    -h|--help)
      sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "Unknown argument: $arg" >&2
      exit 2
      ;;
  esac
done

"$SCRIPT_DIR/init-memory.sh"

# Prevent overlapping dream runs.
exec 9>"$MEMORY_DIR/.dream.lock"
if ! flock -n 9; then
  echo "dream.sh: another dream run is already active; skipping."
  exit 0
fi

has_daily_logs() {
  find "$MEMORY_DIR" -maxdepth 1 -type f -regextype posix-extended \
    -regex '.*/[0-9]{4}-[0-9]{2}-[0-9]{2}\.md' -print -quit | grep -q .
}

has_uncommitted_changes() {
  [ -n "$(git -C "$MEMORY_DIR" status --porcelain)" ]
}

head_sha() {
  git -C "$MEMORY_DIR" rev-parse HEAD
}

last_dream_sha=""
if [ -f "$MEMORY_DIR/.last_dream" ]; then
  last_dream_sha="$(tr -d '[:space:]' < "$MEMORY_DIR/.last_dream")"
fi

# No-op fast path: zero tokens / zero agy invocation on quiet days.
if [ "$FORCE" -eq 0 ] && ! has_daily_logs && ! has_uncommitted_changes; then
  if [ -n "$last_dream_sha" ] && [ "$last_dream_sha" = "$(head_sha)" ]; then
    echo "dream.sh: no changes since last dream; skipping."
    exit 0
  fi
  if [ -z "$last_dream_sha" ] && [ ! -s "$MEMORY_DIR/INDEX.md" ] && \
     ! find "$MEMORY_DIR" -maxdepth 1 -type f -name '*.md' ! -name 'INDEX.md' -print -quit | grep -q .; then
    head_sha > "$MEMORY_DIR/.last_dream"
    echo "dream.sh: memory store is empty; skipping."
    exit 0
  fi
fi

# Resolve agy binary (covers non-login systemd environments).
AGY_BIN="${AGY_BIN:-$(command -v agy 2>/dev/null || echo "$HOME/.local/bin/agy")}"
if [ ! -x "$AGY_BIN" ]; then
  echo "dream.sh: agy binary not found or not executable: $AGY_BIN" >&2
  exit 1
fi

today="$(date -u +%Y-%m-%d)"
now_utc="$(date -u '+%Y-%m-%d %H:%M UTC')"

# Archive raw daily logs and live edits in local git before dreaming touches them.
if has_uncommitted_changes; then
  git -C "$MEMORY_DIR" add -A
  git -C "$MEMORY_DIR" commit -q -m "pre-dream: $now_utc"
fi

agy_args=(
  --print-timeout "$DREAM_TIMEOUT"
  --effort "$DREAM_EFFORT"
  --mode auto
)
if [ -n "${DREAM_MODEL:-}" ]; then
  agy_args+=(--model "$DREAM_MODEL")
fi

# Run from $MEMORY_DIR so unrelated repo rules are not loaded.
(
  cd "$MEMORY_DIR"
  "$AGY_BIN" "${agy_args[@]}" \
    -p "/dream Consolidate, prune, and rebuild INDEX.md for $MEMORY_DIR (today is $today)."
)

# Commit consolidated state so every dream pass is auditable via `git log -p`.
if has_uncommitted_changes; then
  git -C "$MEMORY_DIR" add -A
  git -C "$MEMORY_DIR" commit -q -m "dream: $today"
fi

head_sha > "$MEMORY_DIR/.last_dream"
