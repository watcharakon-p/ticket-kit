#!/usr/bin/env bash

PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." 2>/dev/null && pwd)}"

if [ -n "${CLAUDE_PLUGIN_DATA:-}" ]; then
  USER_CONFIG="${CLAUDE_PLUGIN_DATA}/ticket-config.md"
elif [ -n "${HOME:-}" ]; then
  USER_CONFIG="${HOME}/.claude/ticket-kit/ticket-config.md"
else
  USER_CONFIG="${PLUGIN_ROOT}/rules/ticket-config.md"
fi

printf '<!-- ticket-kit (Claude Code runtime) -->\n'
printf 'Plugin root: %s\n' "$PLUGIN_ROOT"
printf 'User config path: %s\n\n' "$USER_CONFIG"

if [ -f "${PLUGIN_ROOT}/rules/AGENTS.md" ]; then
  cat "${PLUGIN_ROOT}/rules/AGENTS.md"
  printf '\n'
fi

if [ -f "$USER_CONFIG" ]; then
  printf '\n## Active User Config (%s)\n\n' "$USER_CONFIG"
  cat "$USER_CONFIG"
  printf '\n'
elif [ -f "${PLUGIN_ROOT}/rules/ticket-config.md" ]; then
  printf '\n## Active User Config (%s)\n\n' "${PLUGIN_ROOT}/rules/ticket-config.md"
  cat "${PLUGIN_ROOT}/rules/ticket-config.md"
  printf '\n'
fi

exit 0
