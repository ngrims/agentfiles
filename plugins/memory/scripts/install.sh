#!/usr/bin/env bash
# Harness-agnostic installer for the `memory` plugin:
#   1. Initializes ~/.memory/ (chmod 700, INDEX.md, local-only git repo)
#   2. Installs the plugin into the selected/detected agent harness
#   3. Installs and enables the nightly systemd --user dream timer (if available)
#
# Usage:
#   install.sh [--harness auto|agy|none] [--no-timer]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
MEMORY_DIR="${MEMORY_DIR:-$HOME/.memory}"
HARNESS="auto"
INSTALL_TIMER=1

while [ "$#" -gt 0 ]; do
  case "$1" in
    --harness)
      HARNESS="${2:?--harness requires a value (auto|agy|none)}"
      shift 2
      ;;
    --harness=*)
      HARNESS="${1#--harness=}"
      shift
      ;;
    --no-timer)
      INSTALL_TIMER=0
      shift
      ;;
    -h|--help)
      sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 2
      ;;
  esac
done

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

# 1. Initialize ~/.memory/
MEMORY_DIR="$MEMORY_DIR" "$SCRIPT_DIR/init-memory.sh"
echo "initialized $MEMORY_DIR"

# 2. Detect / install harness integration
if [ "$HARNESS" = "auto" ]; then
  if resolve_agy >/dev/null 2>&1; then
    HARNESS="agy"
  else
    HARNESS="none"
    echo "note: no supported agent harness detected on PATH; skipping plugin install (memory store initialized)."
  fi
fi

DREAM_SCRIPT="$SCRIPT_DIR/dream.sh"

case "$HARNESS" in
  agy)
    agy_bin="$(resolve_agy)" || {
      echo "install.sh: agy binary not found" >&2
      exit 1
    }
    "$agy_bin" plugin install "$PLUGIN_DIR"
    if [ -x "$HOME/.gemini/config/plugins/memory/scripts/dream.sh" ]; then
      DREAM_SCRIPT="$HOME/.gemini/config/plugins/memory/scripts/dream.sh"
    fi
    ;;
  none)
    ;;
  *)
    echo "install.sh: unsupported harness '$HARNESS' (supported: auto, agy, none)" >&2
    exit 2
    ;;
esac

# 3. Install nightly systemd --user timer (Linux with user systemd)
if [ "$INSTALL_TIMER" -eq 1 ]; then
  if command -v systemctl >/dev/null 2>&1 && systemctl --user show-environment >/dev/null 2>&1; then
    unit_dir="$HOME/.config/systemd/user"
    mkdir -p "$unit_dir"
    sed "s|@DREAM_SCRIPT@|$DREAM_SCRIPT|g" \
      "$PLUGIN_DIR/examples/systemd/agent-dream.service" \
      > "$unit_dir/agent-dream.service"
    cp "$PLUGIN_DIR/examples/systemd/agent-dream.timer" "$unit_dir/agent-dream.timer"
    systemctl --user daemon-reload
    systemctl --user enable --now agent-dream.timer
    echo "enabled  systemd --user agent-dream.timer -> $DREAM_SCRIPT"
  else
    echo "note: systemd --user unavailable; skipping timer setup (run $DREAM_SCRIPT via cron or manually)."
  fi
fi
