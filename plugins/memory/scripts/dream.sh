#!/usr/bin/env bash
# Nightly (or manual) memory consolidation ("dreaming") for ~/.memory/.
#
# Usage:
#   dream.sh [--force]
#
# Environment overrides:
#   MEMORY_DIR      Default: $HOME/.memory
#   DREAM_HARNESS   Default: auto (currently supports: agy)
#   AGY_BIN         Default: agy on PATH, else $HOME/.local/bin/agy
#   DREAM_TIMEOUT   Default: 5m
#   DREAM_EFFORT    Default: medium
#   DREAM_MODEL     Optional model override

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MEMORY_DIR="${MEMORY_DIR:-$HOME/.memory}"
DREAM_HARNESS="${DREAM_HARNESS:-auto}"
DREAM_TIMEOUT="${DREAM_TIMEOUT:-5m}"
DREAM_EFFORT="${DREAM_EFFORT:-medium}"
FORCE=0

for arg in "$@"; do
  case "$arg" in
    --force) FORCE=1 ;;
    -h|--help)
      sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'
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

resolve_agy() {
  if [ -n "${AGY_BIN:-}" ] && [ -x "$AGY_BIN" ]; then
    printf '%s\n' "$AGY_BIN"
  elif command -v agy >/dev/null 2>&1; then
    command -v agy
  elif [ -x "$HOME/.local/bin/agy" ]; then
    printf '%s\n' "$HOME/.local/bin/agy"
  else
    return 1
  fi
}

last_dream_sha=""
if [ -f "$MEMORY_DIR/.last_dream" ]; then
  last_dream_sha="$(tr -d '[:space:]' < "$MEMORY_DIR/.last_dream")"
fi

# No-op fast path: zero tokens / zero agent invocation on quiet days.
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

if [ "$DREAM_HARNESS" = "auto" ]; then
  if resolve_agy >/dev/null 2>&1; then
    DREAM_HARNESS="agy"
  else
    echo "dream.sh: no supported agent harness found (set DREAM_HARNESS / AGY_BIN)." >&2
    exit 1
  fi
fi

today="$(date -u +%Y-%m-%d)"
now_utc="$(date -u '+%Y-%m-%d %H:%M UTC')"
dream_prompt="/dream Consolidate, prune, and rebuild INDEX.md for $MEMORY_DIR (today is $today)."

# Archive raw daily logs and live edits in local git before dreaming touches them.
if has_uncommitted_changes; then
  git -C "$MEMORY_DIR" add -A
  git -C "$MEMORY_DIR" commit -q -m "pre-dream: $now_utc"
fi

run_dream() {
  case "$DREAM_HARNESS" in
    agy)
      local agy_bin
      agy_bin="$(resolve_agy)" || {
        echo "dream.sh: agy binary not found" >&2
        exit 1
      }
      local agy_args=(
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
        "$agy_bin" "${agy_args[@]}" -p "$dream_prompt"
      )
      ;;
    *)
      echo "dream.sh: unsupported DREAM_HARNESS '$DREAM_HARNESS' (supported: auto, agy)" >&2
      exit 2
      ;;
  esac
}

run_dream

# Commit consolidated state so every dream pass is auditable via `git log -p`.
if has_uncommitted_changes; then
  git -C "$MEMORY_DIR" add -A
  git -C "$MEMORY_DIR" commit -q -m "dream: $today"
fi

head_sha > "$MEMORY_DIR/.last_dream"
