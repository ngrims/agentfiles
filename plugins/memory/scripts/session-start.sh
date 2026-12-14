#!/usr/bin/env bash
# Claude Code SessionStart hook: print rules/memory.md as session context,
# with each Antigravity `@[...](~/.memory/X.md)` include replaced by the file.
# Runs on startup, resume, clear and compact, so memory survives compaction.

set -uo pipefail

rule="$(dirname "$0")/../rules/memory.md"
[ -f "$rule" ] || exit 0

awk -v home="$HOME" '
  NR == 1 && /^---$/ { fm = 1; next }
  fm { if (/^---$/) fm = 0; next }
  match($0, /^@\[[^]]*\]\(~\/[^)]*\)$/) {
    path = $0
    sub(/^@\[[^]]*\]\(~/, home, path)
    sub(/\)$/, "", path)
    while ((getline line < path) > 0) print line
    close(path)
    next
  }
  { print }
' "$rule"
