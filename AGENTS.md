# AGENTS.md

This repository ships an Obsidian PKM template that is Claude-native and Codex-compatible.

## Repository Intent

- Preserve the goals -> projects -> weekly -> daily cascade.
- Keep shared workflow definitions in `vault-template/skills/*/SKILL.md`.
- Installed vaults should expose that shared directory through `.claude/skills` and `.agents/skills`.

## Source Of Truth

- `vault-template/CLAUDE.md` is the Claude-facing root context.
- `vault-template/AGENTS.md` is the Codex-facing root context.
- `vault-template/Projects/Example Project/CLAUDE.md` and `vault-template/Projects/Example Project/AGENTS.md` should stay aligned.
- Shared skill behavior lives in `vault-template/skills/`.
- Claude-specific config lives in `vault-template/.claude/`.
- Codex-specific config lives in `vault-template/.codex/`, with project defaults in `.codex/config.toml`, hook registration in `.codex/hooks.json`, helper scripts in `.codex/scripts/*.sh`, subagents in `.codex/agents/*.toml`, and execpolicy rules in `.codex/rules/*.rules`.

When changing workflows, update the skill file first, then refresh both context files if the user-facing instructions changed.

## Editing Rules

- Prefer additive changes over renaming the project away from Claude.
- Do not duplicate shared skills across `.claude/skills` and `.agents/skills`; keep a single source in `vault-template/skills/`.
- Keep setup docs and scripts honest about what is Claude-only versus portable to Codex.
- Do not silently change the cascade structure or example vault semantics.

## Validation

- Search for stale skill references that still point at repo-local `.claude/skills` or legacy `.codex/skills`.
- Verify setup scripts create `.claude/skills` and `.agents/skills` links to the shared `skills/` directory, plus a legacy `.codex/skills` compatibility link during the migration window.
