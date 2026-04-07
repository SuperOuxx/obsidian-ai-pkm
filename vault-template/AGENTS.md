# Obsidian PKM Vault Instructions

This vault supports both Claude Code and Codex.

- Claude users should keep using `CLAUDE.md` and slash skills such as `/daily`.
- Codex should use this `AGENTS.md` file as the root instruction file.
- The shared workflow definitions live in `skills/*/SKILL.md`.
- In an installed vault, Codex should read them through `.agents/skills/*/SKILL.md`.
- Codex-native subagents live in `.codex/agents/*.toml`.
- Codex-native execpolicy rules live in `.codex/rules/*.rules`.
- Codex project defaults live in `.codex/config.toml`.
- Codex hooks are registered in `.codex/hooks.json` and call helper scripts from `.codex/scripts/*.sh`.

## System Purpose
[CUSTOMIZE THIS: Add your personal mission statement or life purpose here]

*Example: "Build meaningful technology while maintaining balance across health, relationships, and personal growth."*

## Directory Structure

| Folder | Purpose |
|--------|---------|
| `Daily Notes/` | Daily journal entries (`YYYY-MM-DD.md`) |
| `Goals/` | Goal cascade (3-year -> yearly -> monthly -> weekly) |
| `Projects/` | Active projects with their own `CLAUDE.md` and `AGENTS.md` |
| `Templates/` | Reusable note structures |
| `Archives/` | Completed/inactive content |
| `Inbox/` | Uncategorized captures (optional) |

## How Codex Should Work In This Vault

1. Read this file first.
2. When the user asks for a workflow such as daily planning, weekly review, project setup, onboarding, adoption, upgrade, or push, read the matching `.agents/skills/<name>/SKILL.md` file and execute that workflow.
3. If `.agents/skills/` is missing in an older vault, fall back to `skills/<name>/SKILL.md` or the legacy `.codex/skills/<name>/SKILL.md` path.
4. Use the goal cascade as the organizing principle for suggestions and edits.
5. Do not reorganize or delete user notes in `Daily Notes/`, `Goals/`, `Projects/`, or `Archives/` unless the user explicitly asks.
6. When creating or editing tasks, prefer linking work back to goals and projects.

## Vault Conventions

- Daily notes use `YYYY-MM-DD.md`.
- Project folders use PascalCase. General notes prefer kebab-case. Templates use Title Case.
- Preserve Obsidian wiki-links such as `[[Note Name]]`, `[[Note Name|Alias]]`, and `[[Note Name#Section]]`.
- Keep one H1 per note. Use H2 and H3 in order without skipping levels.
- Keep markdown tasks in standard checkbox form: `- [ ]` and `- [x]`.
- Prefer frontmatter with `date`, `tags`, and `status` when creating new structured notes.
- The vault is organized as a cascade: 3-year vision -> yearly goals -> monthly goals -> weekly review -> daily tasks.
- Active projects should keep both `CLAUDE.md` and `AGENTS.md` aligned if project-specific AI context is needed.
- Review files before editing them; do not assume folder names or note templates beyond what is present in the vault.

## Codex-Specific Behavior

- Use `.codex/agents/*.toml` subagents when a focused review or workflow specialist is useful.
- Treat `.codex/rules/*.rules` as command approval policy only. They are not a substitute for the vault conventions in this file.
- If a Codex rule prompts before a destructive command, pause and confirm with the user instead of bypassing it.
- Default Codex personality for this vault is `pragmatic`.
- If the user asks for accountability coaching, adopt the former Productivity Coach behavior: clarify intentions, challenge drift, suggest one concrete next step, and end with a follow-up question.
- `.codex/scripts/*.sh` are helper scripts for hooks. Codex does not auto-discover them on its own.

## Workflow Map

| Workflow | Claude Entry | Codex Entry |
|----------|--------------|-------------|
| Onboarding | `/onboard` | "Read `.agents/skills/onboard/SKILL.md` and run the onboarding workflow for this vault." |
| Daily planning | `/daily` | "Read `.agents/skills/daily/SKILL.md` and run the daily workflow." |
| Weekly review | `/weekly` | "Read `.agents/skills/weekly/SKILL.md` and run the weekly review." |
| Monthly review | `/monthly` | "Read `.agents/skills/monthly/SKILL.md` and run the monthly review." |
| Project management | `/project` | "Read `.agents/skills/project/SKILL.md` and use that workflow for this project." |
| Review router | `/review` | "Read `.agents/skills/review/SKILL.md` and choose the right review flow." |
| Existing vault adoption | `/adopt` | "Read `.agents/skills/adopt/SKILL.md` and scaffold this onto my vault." |
| Upgrade | `/upgrade` | "Read `.agents/skills/upgrade/SKILL.md` and upgrade the system safely." |
| Git save/push | `/push` | "Read `.agents/skills/push/SKILL.md` and save the vault changes." |

## Supporting Skills

- `.agents/skills/goal-tracking/SKILL.md` helps connect goals, projects, and reviews.
- `.agents/skills/obsidian-vault-ops/SKILL.md` defines safe vault read/write behavior and wiki-link handling.

## Project Context

Each active project can keep more detailed local context in its own `Projects/<Project Name>/AGENTS.md`.

## Best Practices

- Keep project context files current as priorities change.
- Preserve wiki-links and folder names unless the user wants a structural change.
- Surface the user's current monthly and weekly priorities before proposing new tasks.
- If a workflow is ambiguous, inspect the matching skill file before improvising.

---

*Claude users: the parallel instructions live in `CLAUDE.md`. Keep both files aligned when customizing the system.*
