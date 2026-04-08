# Task Plan - Environment-Aware Skill Refactoring

## Goal
Refactor all skill definitions (`SKILL.md`) to dynamically select the correct context file (`CLAUDE.md` for Claude Code, `AGENTS.md` for Codex) based on the environment.

## Context File Protocol
Standard logic to be added to skills:
1. Identify if running in Claude or Codex.
2. Set `PRIMARY_CONTEXT`.
3. Read/Glob using `{CLAUDE,AGENTS}.md` patterns where appropriate, but prefer `PRIMARY_CONTEXT`.

## Phases

### Phase 1: Preparation & Definition [COMPLETED]
- [x] Identify target skills.
- [x] Define the standard protocol snippet.

### Phase 2: Core Workflow Skills [COMPLETED]
- [x] Refactor `onboard` (Standardize)
- [x] Refactor `project`
- [x] Refactor `daily`
- [x] Refactor `weekly`
- [x] Refactor `monthly`
- [x] Refactor `goal-tracking`

### Phase 3: System & Migration Skills [COMPLETED]
- [x] Refactor `adopt`
- [x] Refactor `upgrade`
- [x] Refactor `review` (Check routing logic)

### Phase 4: Hooks & Validation [COMPLETED]
- [x] Update `.claude/hooks/session-init.sh`
- [x] Final verification.

## Progress
- Refactored: 9/9
