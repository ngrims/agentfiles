#!/usr/bin/env bash
# Unattended nightly (or manual) dreaming runner for ~/.memory/.
# Self-bootstraps ~/.memory/.git, skips silently on quiet days, snapshots
# before running a headless agent, and rolls back on failure.
#
# Usage: dream.sh --agent agy|claude [--force] [extra agent args...]
# Env:   AGENT_BIN (default: the agent on PATH, else ~/.local/bin/<agent>)

set -euo pipefail

D="$HOME/.memory"
FORCE=0
AGENT=
while [ $# -gt 0 ]; do
  case "$1" in
    --force) FORCE=1; shift ;;
    --agent) AGENT="${2:-}"; shift $(( $# > 1 ? 2 : 1 )) ;;
    -h|--help) sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) break ;;
  esac
done
case "$AGENT" in
  agy|claude) ;;
  *) echo "dream.sh: --agent agy|claude is required" >&2; exit 2 ;;
esac

# Self-bootstraps ~/.memory/.git, skips silently on quiet days, snapshots
# before running headless `agy`, and rolls back on failure.
#
# Usage: dream.sh [--force] [extra agy args...]
# Env:   AGY_BIN (default: agy on PATH, else ~/.local/bin/agy)

set -euo pipefail

D="$HOME/.memory"
FORCE=0
if [ "${1:-}" = "--force" ]; then
  FORCE=1
  shift
elif [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
  sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//'
  exit 0
fi

# Self-bootstrap private local-only git repo in ~/.memory/.
mkdir -p -m 700 "$D"
chmod 700 "$D"
git_mem() {
  git -C "$D" -c user.name=dream -c user.email=dream@localhost -c core.hooksPath=/dev/null -c commit.gpgsign=false "$@"
}
[ -d "$D/.git" ] || git_mem init -q -b main

# Portable atomic lock inside .git/ (no .gitignore needed; works on Linux & macOS).
LOCK="$D/.git/dream.lock"
if ! mkdir "$LOCK" 2>/dev/null; then
  if [ -f "$LOCK/pid" ] && ! kill -0 "$(cat "$LOCK/pid" 2>/dev/null)" 2>/dev/null; then
    rm -rf "$LOCK"
    mkdir "$LOCK" 2>/dev/null || exit 0
  else
    exit 0
  fi
fi
printf '%s\n' "$$" > "$LOCK/pid"
trap 'rm -rf "$LOCK"' EXIT

[ -f "$D/INDEX.md" ] || : > "$D/INDEX.md"
[ -f "$D/PINNED.md" ] || : > "$D/PINNED.md"

if ! git_mem rev-parse --verify HEAD >/dev/null 2>&1; then
  [ -s "$D/INDEX.md" ] || git_mem add -- INDEX.md
  [ -s "$D/PINNED.md" ] || git_mem add -- PINNED.md
  git_mem commit -q --allow-empty -m "init: ~/.memory"
elif ! git_mem cat-file -e HEAD:PINNED.md 2>/dev/null && [ ! -s "$D/PINNED.md" ]; then
  git_mem add -- PINNED.md
  git_mem commit -q -m "init: PINNED.md" -- PINNED.md
fi

today="$(date +%F)"
has_old_daily() {
  local f base
  shopt -s nullglob
  for f in "$D"/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9].md; do
    base="${f##*/}"
    if [[ "${base%.md}" < "$today" ]]; then
      return 0
    fi
  done
  return 1
}
has_dirty() { [ -n "$(git_mem status --porcelain)" ]; }

# Silent no-op on quiet days (zero tokens, zero cron noise).
if [ "$FORCE" -eq 0 ] && ! has_old_daily && ! has_dirty; then
  exit 0
fi

BIN="${AGENT_BIN:-$(command -v "$AGENT" 2>/dev/null || echo "$HOME/.local/bin/$AGENT")}"
if [ ! -x "$BIN" ]; then
  echo "dream.sh: $AGENT binary not found: $BIN" >&2
  exit 1
fi

orig_sha="$(git_mem rev-parse --verify HEAD 2>/dev/null || true)"
if has_dirty; then
  git_mem add -A
  git_mem commit -q -m "pre-dream: $(date '+%F %H:%M')"
fi
pre_sha="$(git_mem rev-parse --verify HEAD 2>/dev/null || true)"

task="Consolidate, prune, curate PINNED.md, and rebuild INDEX.md for ~/.memory/ (today is $today)."
dream() {
  cd "$D"
  if [ "$AGENT" = claude ]; then
    "$BIN" -p "/memory:dream $task" "$@" --permission-mode acceptEdits \
      --allowedTools "Bash(git *)" "Bash(rm *)" "Bash(mkdir *)" "Bash(chmod *)" "Bash(date *)" "Bash(ls *)" < /dev/null
  else
    "$BIN" --print-timeout 15m --mode auto "$@" -p "/dream $task"
  fi
}
if ! ( dream "$@" ); then
  if [ -n "$pre_sha" ]; then
    git_mem reset -q --hard "$pre_sha"
    git_mem clean -q -fd
    if [ -n "$orig_sha" ] && [ "$orig_sha" != "$pre_sha" ]; then
      git_mem reset -q "$orig_sha"
    fi
  fi
  echo "dream.sh: dreaming failed; rolled back to pre-dream state." >&2
  exit 1
fi

[ -f "$D/INDEX.md" ] || : > "$D/INDEX.md"
[ -f "$D/PINNED.md" ] || : > "$D/PINNED.md"
if has_dirty; then
  git_mem add -A
  git_mem commit -q -m "dream: $today"
fi
