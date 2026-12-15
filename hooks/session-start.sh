#!/usr/bin/env bash

PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." 2>/dev/null && pwd)}"

if [ -n "${CLAUDE_PLUGIN_DATA:-}" ]; then
  USER_CONFIG="${CLAUDE_PLUGIN_DATA}/ticket-config.md"
  USER_ADAPTERS_DIR="${CLAUDE_PLUGIN_DATA}/adapters"
elif [ -n "${HOME:-}" ]; then
  USER_CONFIG="${HOME}/.claude/ticket-kit/ticket-config.md"
  USER_ADAPTERS_DIR="${HOME}/.claude/ticket-kit/adapters"
else
  USER_CONFIG="${PLUGIN_ROOT}/rules/ticket-config.md"
  USER_ADAPTERS_DIR="${PLUGIN_ROOT}/adapters"
fi

printf '<!-- ticket-kit (Claude Code runtime) -->\n'
printf 'Plugin root: %s\n' "$PLUGIN_ROOT"
printf 'User config path: %s\n' "$USER_CONFIG"
printf 'User adapters dir: %s\n' "$USER_ADAPTERS_DIR"

if [ -d "$USER_ADAPTERS_DIR" ] && [ "$USER_ADAPTERS_DIR" != "${PLUGIN_ROOT}/adapters" ]; then
  CUSTOM_ADAPTERS=""
  for f in "$USER_ADAPTERS_DIR"/*.md; do
    [ -e "$f" ] || continue
    name="$(basename "$f" .md)"
    [ "$name" = "README" ] || [ "$name" = "adapter.template" ] && continue
    if [ -n "$CUSTOM_ADAPTERS" ]; then
      CUSTOM_ADAPTERS="${CUSTOM_ADAPTERS}, ${name}"
    else
      CUSTOM_ADAPTERS="${name}"
    fi
  done
  if [ -n "$CUSTOM_ADAPTERS" ]; then
    printf 'User custom adapters: %s\n' "$CUSTOM_ADAPTERS"
  fi
fi
printf '\n'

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
