#!/usr/bin/env bash
# Unattended nightly (or manual) dreaming runner for ~/.memory/.
# Self-bootstraps ~/.memory/.git, skips silently on quiet days, snapshots
# before running a headless agent, checks invariants, and rolls back on failure.
#
# Usage: dream.sh --agent agy|claude [--force] [extra agent args...]
# Env:   AGENT_BIN (absolute path; default: the agent on PATH, else ~/.local/bin/<agent>)

set -euo pipefail

D="$HOME/.memory"
FORCE=0
AGENT=
while [ $# -gt 0 ]; do
  case "$1" in
    --force) FORCE=1; shift ;;
    --agent) AGENT="${2:-}"; shift $(( $# > 1 ? 2 : 1 )) ;;
    --agent=*) AGENT="${1#*=}"; shift ;;
    -h|--help) sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) break ;;
  esac
done
case "$AGENT" in
  agy|claude) ;;
  *) echo "dream.sh: --agent agy|claude is required, before any agent flags" >&2; exit 2 ;;
esac

# Self-bootstrap private local-only git repo in ~/.memory/.
mkdir -p -m 700 "$D"
chmod 700 "$D"
cd "$D"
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
  if [ "$AGENT" = claude ]; then
    "$BIN" -p "/common-memory:dream $task" "$@" --permission-mode bypassPermissions < /dev/null
  else
    "$BIN" --print-timeout 15m --mode auto "$@" -p "/dream $task"
  fi
}
rollback() {
  if [ -n "$pre_sha" ]; then
    git_mem reset -q --hard "$pre_sha"
    git_mem clean -q -fd
    if [ -n "$orig_sha" ] && [ "$orig_sha" != "$pre_sha" ]; then
      git_mem reset -q "$orig_sha"
    fi
  fi
}

# Portable (Bash 3.2+) post-dream invariant checks.
# Hard-fails (triggers rollback) on @[...](...) includes in PINNED.md/INDEX.md;
# warns to stderr on soft cap/layout/index drift to avoid nightly rollback loops.
check_memory() (
  export LC_ALL=C
  shopt -s dotglob nullglob
  hard_fail=0
  nl=$'\n'
  want=""

  for base in PINNED.md INDEX.md; do
    if sed 's/`[^`]*`//g' "$D/$base" | grep -E '@\[[^]]*\]\(' >/dev/null; then
      echo "dream.sh: error: $base contains an @[...](...) include" >&2
      hard_fail=1
    fi
  done

  lines="$(awk 'END { print NR + 0 }' "$D/PINNED.md")"
  bytes="$(wc -c < "$D/PINNED.md" | tr -d '[:space:]')"
  [ "$lines" -le 25 ] || echo "dream.sh: warning: PINNED.md has $lines lines (limit 25)" >&2
  [ "$bytes" -le 2500 ] || echo "dream.sh: warning: PINNED.md has $bytes bytes (limit 2500)" >&2

  bytes="$(wc -c < "$D/INDEX.md" | tr -d '[:space:]')"
  [ "$bytes" -le 4000 ] || echo "dream.sh: warning: INDEX.md has $bytes bytes (limit 4000)" >&2
  max_line="$(awk 'length($0) > m { m = length($0) } END { print m + 0 }' "$D/INDEX.md")"
  [ "$max_line" -le 150 ] || echo "dream.sh: warning: INDEX.md has a $max_line-byte line (limit 150)" >&2

  for f in "$D"/*; do
    base="${f##*/}"
    if [ -d "$f" ]; then
      [ "$base" = ".git" ] || echo "dream.sh: warning: unexpected subdirectory: $base" >&2
      continue
    fi
    case "$base" in
      INDEX.md|PINNED.md) ;;
      [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9].md)
        if [[ "${base%.md}" < "$today" ]]; then
          echo "dream.sh: warning: old daily log still present: $base" >&2
        fi
        ;;
      *.md)
        want="${want:+$want$nl}$base"
        lines="$(awk 'END { print NR + 0 }' "$f")"
        [ "$lines" -le 80 ] || echo "dream.sh: warning: $base has $lines lines (limit 80)" >&2
        ;;
    esac
  done

  bad_lines="$(grep -vnE '^(- \[[^]]+\]\([^)]+\))?$' "$D/INDEX.md" || true)"
  [ -z "$bad_lines" ] || printf 'dream.sh: warning: INDEX.md has unexpected line format:\n%s\n' "$bad_lines" >&2

  have="$(sed -n 's/^- \[[^]]\{1,\}\](\([^)]\{1,\}\))$/\1/p' "$D/INDEX.md")"
  if [ "$have" != "$want" ]; then
    echo "dream.sh: warning: INDEX.md links differ from sorted memory files" >&2
    echo "  want: $(printf '%s' "${want:-<none>}" | tr '\n' ' ')" >&2
    echo "  have: $(printf '%s' "${have:-<none>}" | tr '\n' ' ')" >&2
  fi

  return "$hard_fail"
)

if ! dream "$@"; then
  rollback
  echo "dream.sh: dreaming failed; rolled back to pre-dream state." >&2
  exit 1
fi

[ -f "$D/INDEX.md" ] || : > "$D/INDEX.md"
[ -f "$D/PINNED.md" ] || : > "$D/PINNED.md"
if ! check_memory; then
  rollback
  echo "dream.sh: post-dream check failed; rolled back to pre-dream state." >&2
  exit 1
fi
if has_dirty; then
  git_mem add -A
  git_mem commit -q -m "dream: $today"
fi
