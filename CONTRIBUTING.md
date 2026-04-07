# Contributing to Obsidian PKM for Claude Code and Codex

Thanks for your interest in contributing! This project aims to be the best AI-powered accountability system for Obsidian, and community contributions make it better for everyone.

## Ways to Contribute

### Report Bugs
- Open an [issue](https://github.com/ballred/obsidian-claude-pkm/issues/new) with steps to reproduce
- Include your OS, agent (`Claude Code` or `Codex`), version, and relevant vault structure

### Suggest Features
- Open an issue with the `enhancement` label
- Describe the problem you're solving, not just the solution
- Bonus: explain how it connects to the goal cascade

### Submit Code
1. Fork the repo
2. Create a feature branch (`git checkout -b feature/my-improvement`)
3. Make your changes in `vault-template/`
4. Test by copying to a fresh vault and running the affected skills
5. Commit with a clear message
6. Open a PR against `main`

### Improve Documentation
- Fix typos, clarify instructions, add examples
- Documentation PRs are always welcome and easy to review

## Good First Issues

Look for issues labeled [`good first issue`](https://github.com/ballred/obsidian-claude-pkm/issues?q=is%3Aissue+is%3Aopen+label%3A%22good+first+issue%22). These are scoped tasks that don't require deep knowledge of the full system.

Good candidates for first contributions:
- **New goal templates** — Add alternative goal structures (OKRs, SMART goals, theme-based)
- **New personas** — Extend Claude output styles or Codex accountability guidance in `AGENTS.md`
- **Template variations** — Alternative daily/weekly note formats
- **Documentation** — Improve setup guides, add workflow examples, fix unclear instructions
- **Rule files** — Add new path-specific conventions (e.g., health tracking, learning logs)

## Architecture Overview

Understanding the system helps you contribute effectively:

```
vault-template/
├── skills/           # Shared skill source for both Claude and Codex
├── .claude/
│   ├── skills/       # Symlink to ../skills in installed vaults
│   ├── agents/       # Claude multi-turn personas
│   ├── hooks/        # Bash scripts triggered by events
│   ├── rules/        # Always-loaded context conventions
│   ├── output-styles/# Tone/persona configurations
│   └── settings.json # Permissions, env vars, hook config
├── .codex/
│   ├── skills/       # Symlink to ../skills in installed vaults
│   ├── agents/       # Codex subagents (*.toml)
│   ├── config.toml   # Codex project defaults
│   ├── hooks.json    # Codex hook registration
│   ├── rules/        # Codex execpolicy files
│   └── scripts/      # Hook helper scripts
├── Goals/            # The cascade files
├── Templates/        # Note templates
├── CLAUDE.md         # Root context file for Claude
└── AGENTS.md         # Root context file for Codex
```

### Key Design Principles

1. **Zero dependencies** — No npm, no Python, no external tools. Everything is bash + markdown. This is intentional — keep it that way.

2. **The cascade is the moat** — Every feature should strengthen the connection between goals → projects → daily tasks. If a feature doesn't connect to the cascade, it probably doesn't belong.

3. **Skills, not scripts** — Skills are markdown workflows stored once in `vault-template/skills/`. Setup links them into `.claude/skills/` and `.codex/skills/` inside installed vaults.

4. **Agents have opinions** — Agents aren't generic assistants. The goal-aligner should challenge you. The weekly-reviewer should ask uncomfortable questions. Codex coaching guidance belongs in `AGENTS.md`, not in a fake output-style directory.

5. **User content is sacred** — Never modify Daily Notes, Goals, Projects, or Archives without explicit user confirmation. System files in `.claude/`, `.codex/`, and `skills/` are fair game for upgrades.

## Adding a New Skill

1. Create `vault-template/skills/your-skill/SKILL.md`
2. Add YAML frontmatter:
   ```yaml
   ---
   name: your-skill
   description: One-line description of what it does.
   allowed-tools: Read, Write, Edit, Glob, Grep
   model: sonnet
   user-invocable: true
   ---
   ```
3. Write the skill prompt — describe the workflow, output format, and integration points
4. Add it to `vault-template/CLAUDE.md` skills table
5. Add the Codex entry guidance to `vault-template/AGENTS.md` if users should invoke it there too
6. Update `README.md` skills table or Codex guidance if needed
7. Test in a fresh vault

## Adding a New Agent

1. Create `vault-template/.claude/agents/your-agent.md` for Claude if the behavior is Claude-specific.
2. Create `vault-template/.codex/agents/your-agent.toml` if Codex needs a matching native subagent.
3. For Claude, use frontmatter such as `memory: project` when cross-session behavior is important.
4. For Codex, define `name`, `description`, `sandbox_mode`, and `developer_instructions` in TOML.
5. Add the agent to `vault-template/CLAUDE.md` and update `vault-template/AGENTS.md` if the behavior affects Codex instructions.
6. Test the behavior from both agent entry points you changed.

## Code Style

- **Markdown** — Keep vault writing conventions aligned across `vault-template/CLAUDE.md`, `vault-template/AGENTS.md`, and the shared skills
- **Bash scripts** — POSIX-compatible where possible, handle both macOS and Linux
- **Commit messages** — Imperative mood, concise summary, body for context
- **File naming** — Skills: `SKILL.md`. Claude agents: `kebab-case.md`. Codex subagents: `kebab-case.toml`. Claude rules: `kebab-case.md`. Codex rules: `kebab-case.rules`.

## Testing

There's no automated test suite (yet). To test your changes:

1. Copy `vault-template/` to a temporary location
2. Open it as an Obsidian vault
3. Start Claude Code or Codex in that directory
4. Run the affected workflows
5. Verify the output matches expectations for the agent(s) you changed

## Questions?

Open an issue or start a discussion. We're happy to help you find the right place to contribute.
