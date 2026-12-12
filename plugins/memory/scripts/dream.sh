#!/usr/bin/env bash
# Unattended nightly (or manual) memory dreaming runner for ~/.memory/.
# Skips with zero tokens on quiet days; commits pre/post snapshots to local git.
#
# Usage: dream.sh [--force]
# Env:   MEMORY_DIR (~/.memory), DREAM_HARNESS (auto|agy), AGY_BIN,
#        DREAM_TIMEOUT (5m), DREAM_EFFORT (medium), DREAM_MODEL

set -euo pipefail

MEMORY_DIR="${MEMORY_DIR:-$HOME/.memory}"
DREAM_HARNESS="${DREAM_HARNESS:-auto}"
DREAM_TIMEOUT="${DREAM_TIMEOUT:-5m}"
DREAM_EFFORT="${DREAM_EFFORT:-medium}"
FORCE=0

for arg in "$@"; do
  case "$arg" in
    --force) FORCE=1 ;;
    -h|--help) sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Unknown argument: $arg" >&2; exit 2 ;;
  esac
done

if [ ! -d "$MEMORY_DIR/.git" ]; then
  echo "dream.sh: $MEMORY_DIR is not initialized as a local git repo (see README.md)." >&2
  exit 1
fi

exec 9>"$MEMORY_DIR/.dream.lock"
flock -n 9 || { echo "dream.sh: already running; skipping."; exit 0; }

has_daily_logs() {
  find "$MEMORY_DIR" -maxdepth 1 -type f -regextype posix-extended \
    -regex '.*/[0-9]{4}-[0-9]{2}-[0-9]{2}\.md' -print -quit | grep -q .
}
has_uncommitted() { [ -n "$(git -C "$MEMORY_DIR" status --porcelain)" ]; }
head_sha() { git -C "$MEMORY_DIR" rev-parse HEAD; }

resolve_agy() {
  if [ -n "${AGY_BIN:-}" ] && [ -x "$AGY_BIN" ]; then printf '%s\n' "$AGY_BIN"
  elif command -v agy >/dev/null 2>&1; then command -v agy
  elif [ -x "$HOME/.local/bin/agy" ]; then printf '%s\n' "$HOME/.local/bin/agy"
  else return 1; fi
}

last_sha="$( [ -f "$MEMORY_DIR/.last_dream" ] && tr -d '[:space:]' < "$MEMORY_DIR/.last_dream" || true )"

# No-op fast path: zero tokens on quiet days.
if [ "$FORCE" -eq 0 ] && ! has_daily_logs && ! has_uncommitted; then
  if [ -n "$last_sha" ] && [ "$last_sha" = "$(head_sha)" ]; then
    echo "dream.sh: no changes since last dream; skipping."
    exit 0
  fi
  if [ -z "$last_sha" ] && [ ! -s "$MEMORY_DIR/INDEX.md" ] && \
     ! find "$MEMORY_DIR" -maxdepth 1 -type f -name '*.md' ! -name 'INDEX.md' -print -quit | grep -q .; then
    head_sha > "$MEMORY_DIR/.last_dream"
    echo "dream.sh: memory store is empty; skipping."
    exit 0
  fi
fi

if [ "$DREAM_HARNESS" = "auto" ]; then
  resolve_agy >/dev/null 2>&1 && DREAM_HARNESS="agy" || {
    echo "dream.sh: no supported agent harness found (set DREAM_HARNESS / AGY_BIN)." >&2
    exit 1
  }
fi

today="$(date -u +%Y-%m-%d)"
now_utc="$(date -u '+%Y-%m-%d %H:%M UTC')"
prompt="/dream Consolidate, prune, and rebuild INDEX.md for $MEMORY_DIR (today is $today)."

if has_uncommitted; then
  git -C "$MEMORY_DIR" add -A
  git -C "$MEMORY_DIR" commit -q -m "pre-dream: $now_utc"
fi

case "$DREAM_HARNESS" in
  agy)
    agy_bin="$(resolve_agy)"
    agy_args=(--print-timeout "$DREAM_TIMEOUT" --effort "$DREAM_EFFORT" --mode auto)
    [ -n "${DREAM_MODEL:-}" ] && agy_args+=(--model "$DREAM_MODEL")
    ( cd "$MEMORY_DIR" && "$agy_bin" "${agy_args[@]}" -p "$prompt" )
    ;;
  *)
    echo "dream.sh: unsupported DREAM_HARNESS '$DREAM_HARNESS' (supported: auto, agy)" >&2
    exit 2
    ;;
esac

if has_uncommitted; then
  git -C "$MEMORY_DIR" add -A
  git -C "$MEMORY_DIR" commit -q -m "dream: $today"
fi

head_sha > "$MEMORY_DIR/.last_dream"
