#!/bin/bash
# Suggest relevant shared skills when the user explicitly asks for help.

set -euo pipefail

PAYLOAD="$(cat)"
PROMPT=""
if command -v python3 >/dev/null 2>&1; then
  PROMPT=$(printf '%s' "$PAYLOAD" | python3 -c 'import json,sys; data=json.load(sys.stdin); print(data.get("prompt",""))' 2>/dev/null || true)
elif command -v python >/dev/null 2>&1; then
  PROMPT=$(printf '%s' "$PAYLOAD" | python -c 'import json,sys; data=json.load(sys.stdin); print(data.get("prompt",""))' 2>/dev/null || true)
fi

if [ -z "$PROMPT" ]; then
  exit 0
fi

if ! printf '%s' "$PROMPT" | grep -iqE '\b(skills?|commands?|what can|help me|available|workflow)\b'; then
  exit 0
fi

for candidate in ".agents/skills" "skills" ".claude/skills" ".codex/skills"; do
  if [ -d "$candidate" ]; then
    SKILLS_DIR="$candidate"
    break
  fi
done

if [ -z "${SKILLS_DIR:-}" ]; then
  exit 0
fi

printf 'Available shared workflows from %s:\n' "$SKILLS_DIR"
for skill_dir in "$SKILLS_DIR"/*/; do
  [ -d "$skill_dir" ] || continue
  [ -f "$skill_dir/SKILL.md" ] || continue
  skill_name=$(basename "$skill_dir")
  skill_body=$(tr -d '\r' < "$skill_dir/SKILL.md")
  desc=$(printf '%s\n' "$skill_body" | sed -n '/^---$/,/^---$/{ /^description:/{ s/^description: *//; p; q; } }')
  invocable=$(printf '%s\n' "$skill_body" | sed -n '/^---$/,/^---$/{ /^user-invocable:/{ s/^user-invocable: *//; p; q; } }')
  if [ -z "$desc" ]; then
    desc="No description in frontmatter"
  fi
  if [ "$invocable" = "true" ]; then
    printf '%s\n' "- $skill_name: $desc"
  else
    printf '%s\n' "- $skill_name (auto): $desc"
  fi
done
printf '%s\n' "Codex-native project skills live under .agents/skills when available."
printf '%s\n' "Read AGENTS.md, then inspect the matching skill file before improvising."
