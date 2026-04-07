#!/bin/bash
# Build SessionStart developer context for Codex.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
VAULT_PATH="$(pwd)"
TODAY="$(date +%Y-%m-%d)"

GOALS_DIR="Goals"
PROJECTS_DIR="Projects"

STATUS_LINE=""
if [ -x "$SCRIPT_DIR/statusline.sh" ]; then
  STATUS_LINE="$("$SCRIPT_DIR/statusline.sh" 2>/dev/null || true)"
fi

WEEKLY_REVIEW="$VAULT_PATH/$GOALS_DIR/3. Weekly Review.md"
ONE_BIG_THING=""
LAST_REVIEW_LINE=""
if [ -f "$WEEKLY_REVIEW" ]; then
  ONE_BIG_THING=$(grep -A 1 "ONE Big Thing" "$WEEKLY_REVIEW" 2>/dev/null | tail -1 | sed 's/^[> ]*//' | sed 's/^[[:space:]]*//' || true)
  LAST_REVIEW_DATE=$(grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' "$WEEKLY_REVIEW" 2>/dev/null | tail -1 || true)
  if [ -n "$LAST_REVIEW_DATE" ]; then
    LAST_EPOCH=$(date -d "$LAST_REVIEW_DATE" +%s 2>/dev/null || true)
    NOW_EPOCH=$(date +%s)
    if [ -n "$LAST_EPOCH" ] && [ -n "$NOW_EPOCH" ]; then
      DAYS_SINCE=$(( (NOW_EPOCH - LAST_EPOCH) / 86400 ))
      if [ "$DAYS_SINCE" -gt 7 ]; then
        LAST_REVIEW_LINE="Weekly review overdue: $DAYS_SINCE days since last review."
      else
        LAST_REVIEW_LINE="Last weekly review: $DAYS_SINCE days ago."
      fi
    fi
  fi
fi

PROJECT_COUNT=0
if [ -d "$VAULT_PATH/$PROJECTS_DIR" ]; then
  PROJECT_COUNT=$(find "$VAULT_PATH/$PROJECTS_DIR" -maxdepth 2 \( -name "AGENTS.md" -o -name "CLAUDE.md" \) -type f 2>/dev/null | wc -l | tr -d ' ')
fi

printf 'Vault session context:\n'
printf '%s\n' "- Root: $VAULT_PATH"
printf '%s\n' "- Today: $TODAY"
if [ -n "$ONE_BIG_THING" ]; then
  printf '%s\n' "- ONE Big Thing: $ONE_BIG_THING"
fi
if [ -n "$LAST_REVIEW_LINE" ]; then
  printf '%s\n' "- $LAST_REVIEW_LINE"
fi
if [ "$PROJECT_COUNT" -gt 0 ]; then
  printf '%s\n' "- Active projects: $PROJECT_COUNT"
fi
if [ -n "$STATUS_LINE" ]; then
  printf '%s\n' "- $STATUS_LINE"
fi
printf '%s\n' "- Read AGENTS.md before editing vault files."
