#!/usr/bin/env bash
# Claude Code SessionStart hook: print rules/memory.md as session context,
# with each Antigravity `@[...](~/.memory/X.md)` include replaced by the file.
# Runs on startup, resume, clear and compact, so memory survives compaction.

mkdir -p -m 700 "$HOME/.memory"

awk '
  NR == 1 && /^---$/ { fm = 1; next }
  fm { if (/^---$/) fm = 0; next }
  /^@\[[^]]*\]\(~\/[^)]*\)$/ {
    p = ENVIRON["HOME"] substr($0, index($0, "](~") + 3)
    sub(/\)$/, "", p)
    while ((getline l < p) > 0) print l
    close(p)
    next
  }
  { print }
' "$(dirname "$0")/../rules/memory.md"
