**[Take the quick poll](https://github.com/ballred/obsidian-claude-pkm/discussions/4)** - Help shape what gets built next!

---

# Obsidian PKM for Claude Code and Codex

**Not another PKM starter kit.** This is an execution system that connects your 3-year vision to what you do today and holds you accountable with AI.

Claude Code is still the native experience. Codex compatibility is included through `AGENTS.md` files plus a shared `skills/` directory that the setup scripts link into both `.claude/skills/` and `.codex/skills/`.

```
3-Year Vision --> Yearly Goals --> Projects --> Monthly Goals --> Weekly Review --> Daily Tasks
                                      |
                              /project new
                         (the bridge layer)
```

Every layer connects. `/daily` surfaces your ONE Big Thing from the weekly review. `/weekly` shows project progress. `/monthly` checks quarterly milestones. `/goal-tracking` knows which goals have no active project. Nothing falls through the cracks.

**v3.1** - Zero dependencies - MIT License

## The Cascade

The #1 reason people star this repo: **"I want goals -> projects -> daily notes -> tasks to actually connect."**

| Layer | File | Skill | What It Does |
|-------|------|-------|-------------|
| Vision | `Goals/0. Three Year Goals.md` | `/goal-tracking` | Life areas, long-term direction |
| Annual | `Goals/1. Yearly Goals.md` | `/goal-tracking` | Measurable objectives, quarterly milestones |
| Projects | `Projects/*/CLAUDE.md` or `Projects/*/AGENTS.md` | `/project` | Active initiatives linked to goals |
| Monthly | `Goals/2. Monthly Goals.md` | `/monthly` | Roll up weekly reviews, check quarterly progress |
| Weekly | `Goals/3. Weekly Review.md` | `/weekly` | Reflect, realign, plan next week |
| Daily | `Daily Notes/YYYY-MM-DD.md` | `/daily` | Morning planning, evening reflection |

### How It Flows

**Morning** - `/daily` creates today's note, shows your week's ONE Big Thing and active project next-actions. You pick your focus.

**Evening** - `/daily` summarizes which goals and projects got attention today. Unlinked tasks get flagged.

**Sunday** - `/weekly` reads all your daily notes, scans project status, calculates goal progress, and helps you plan next week. Optional agent team mode parallelizes the collection.

**End of month** - `/monthly` rolls up the weekly reviews, checks quarterly milestones against yearly goals, and sets next month's priorities.

**Ad hoc** - `/project new` creates a project linked to a goal. `/project status` shows a dashboard. `/review` auto-detects the right review type based on context.

## Quick Start

### Prerequisites
- [Obsidian](https://obsidian.md/) installed
- [Claude Code CLI](https://docs.anthropic.com/en/docs/claude-code) or Codex CLI installed
- Git installed

### Setup

```bash
# Clone and set up
git clone https://github.com/ballred/obsidian-claude-pkm.git
cd obsidian-claude-pkm
chmod +x scripts/setup.sh && ./scripts/setup.sh

# Open vault in Obsidian, then start your coding agent:
cd ~/your-vault-location
claude

# or
codex
```

On first run:

- Claude: run `/onboard` to personalize your vault.
- Codex: ask it to read `AGENTS.md` and run the onboarding workflow from `.codex/skills/onboard/SKILL.md`.

### Already have a vault?

You do not need to start from the template. Claude users can run `/adopt` from the root of an existing Obsidian vault. Codex users can ask it to read `.codex/skills/adopt/SKILL.md` and run the adopt workflow. Your vault structure stays untouched.

```bash
cd ~/your-existing-vault
claude
# then type: /adopt

# or with Codex:
codex
# then ask it to run the adopt workflow from .codex/skills/adopt/SKILL.md
```

### Windows

```bash
git clone https://github.com/ballred/obsidian-claude-pkm.git
cd obsidian-claude-pkm
scripts\setup.bat
```

## Skills (Slash Commands)

| Skill | Command | Purpose |
|-------|---------|---------|
| Daily | `/daily` | Morning planning, midday check-in, evening reflection |
| Weekly | `/weekly` | 30-min weekly review with project rollup |
| Monthly | `/monthly` | Monthly review, quarterly milestone check |
| Project | `/project` | Create, track, archive projects linked to goals |
| Review | `/review` | Smart router - detects morning/Sunday/end-of-month context |
| Push | `/push` | Commit and push vault changes to Git |
| Onboard | `/onboard` | Interactive setup + load vault context |
| Adopt | `/adopt` | Scaffold onto an existing vault (BYOV) |
| Upgrade | `/upgrade` | Update to latest version, preserving your content |
| Goal Tracking | *(auto)* | Track progress across the full cascade |
| Vault Ops | *(auto)* | Read/write files, manage wiki-links |

## Using Codex

Codex does not invoke Claude slash skills directly. Instead, it reads `AGENTS.md` files and can execute the same workflows by following the relevant skill spec under `.codex/skills/`.

```text
Read AGENTS.md and run the daily workflow from .codex/skills/daily/SKILL.md
Read AGENTS.md and run the weekly review from .codex/skills/weekly/SKILL.md
Read Projects/MyProject/AGENTS.md and help me update the next actions
```

## AI Agents

Four specialized agents are included for Claude, with Codex-native subagent equivalents:

| Agent | What It Does |
|-------|-------------|
| `goal-aligner` | Audits daily activity against stated goals. Flags misalignment. |
| `weekly-reviewer` | Facilitates the 3-phase weekly review. Learns your reflection style. |
| `note-organizer` | Fixes broken links, consolidates duplicates, maintains vault hygiene. |
| `inbox-processor` | GTD-style inbox processing - categorize, clarify, organize. |

```bash
claude "Use the goal-aligner agent to analyze my last 2 weeks"
codex "Use the goal-aligner subagent to analyze my last 2 weeks"
```

Claude agents live in `.claude/agents/*.md`. Codex uses native subagents from `.codex/agents/*.toml` with explicit sandbox modes for read-only audits versus workspace-write workflows.

## Coaching Mode

Claude keeps the `coach` output style. Codex uses native defaults instead:

```bash
# Claude
/output-style coach

# Codex
codex
# then ask:
# "Read AGENTS.md and respond in accountability-coach mode for this session."
```

For Codex, the native configuration lives in `.codex/config.toml` with `personality = "pragmatic"`. The stronger coaching behavior is described in `AGENTS.md` instead of a fake scanned output-style directory.

## Automation

**Zero dependencies.** Everything runs on bash and markdown.

- **Claude auto-commit** - Claude can still auto-commit through its native hook system
- **Codex session context** - On supported platforms, Codex SessionStart hooks surface your ONE Big Thing, active project count, and vault stats
- **Codex skill discovery** - On supported platforms, Codex UserPromptSubmit hooks can suggest relevant shared workflows when you ask for help
- **Codex execpolicy** - Native `.codex/rules/*.rules` files prompt before destructive git and filesystem commands outside the sandbox
- **Vault conventions** - Markdown, project, and productivity expectations live in `AGENTS.md`, `CLAUDE.md`, and the shared skills

Codex hooks are configured through `.codex/hooks.json` and currently do not run on native Windows Codex sessions.

## Structure

```
Your Vault:
- AGENTS.md                    # Root context for Codex
- CLAUDE.md                    # Root context for Claude Code
- skills/                      # Shared skill source
- .claude/
  - agents/                    # Claude agent configs
  - skills/                    # Symlink to ../skills
  - hooks/                     # Claude hook scripts
  - rules/                     # Claude rules and conventions
  - output-styles/             # Claude output styles
  - settings.json              # Claude permissions and hooks
- .codex/
  - agents/                    # Codex subagents (*.toml)
  - skills/                    # Symlink to ../skills
  - config.toml                # Codex project defaults
  - hooks.json                 # Codex hook registration
  - rules/                     # Codex execpolicy rules (*.rules)
  - scripts/                   # Codex hook helper scripts
- Daily Notes/                 # YYYY-MM-DD.md
- Goals/                       # The cascade (3-year -> weekly)
- Projects/                    # Active projects with CLAUDE.md / AGENTS.md
- Templates/                   # Reusable note structures
- Archives/                    # Completed/inactive content
- Inbox/                       # Quick captures (optional)
```

## Upgrading

### Built-in upgrade (v3.1+)

```bash
/upgrade check    # Preview what's changed
/upgrade          # Interactive upgrade with backup
```

The upgrade skill creates a timestamped backup, shows diffs for each changed file, and never touches your content folders (Daily Notes, Goals, Projects, etc.).

### Manual upgrade from v2.1

```bash
# Copy shared skill source
cp -r vault-template/skills your-vault/

# Link shared skills into both agent directories
ln -s ../skills your-vault/.claude/skills
ln -s ../skills your-vault/.codex/skills

# Update agents, Codex config, rules, and helper scripts
cp vault-template/.claude/agents/*.md your-vault/.claude/agents/
cp vault-template/.claude/hooks/* your-vault/.claude/hooks/
cp vault-template/.claude/rules/*.md your-vault/.claude/rules/
cp vault-template/.claude/settings.json your-vault/.claude/
cp vault-template/.codex/agents/*.toml your-vault/.codex/agents/
cp vault-template/.codex/config.toml your-vault/.codex/
cp vault-template/.codex/hooks.json your-vault/.codex/
cp vault-template/.codex/rules/*.rules your-vault/.codex/rules/
cp vault-template/.codex/scripts/*.sh your-vault/.codex/scripts/
cp vault-template/AGENTS.md your-vault/
chmod +x your-vault/.claude/hooks/*.sh
chmod +x your-vault/.codex/scripts/*.sh
```

### From v1.x

```bash
cp -r vault-template/.claude-plugin your-vault/
cp -r vault-template/.claude your-vault/
cp -r vault-template/.codex your-vault/
cp -r vault-template/skills your-vault/
ln -s ../skills your-vault/.claude/skills
ln -s ../skills your-vault/.codex/skills
cp vault-template/CLAUDE.md your-vault/
cp vault-template/AGENTS.md your-vault/
chmod +x your-vault/.claude/hooks/*.sh
chmod +x your-vault/.codex/scripts/*.sh
```

## Documentation

- **[Setup Guide](docs/SETUP_GUIDE.md)** - Detailed installation instructions
- **[Customization](docs/CUSTOMIZATION.md)** - Make it yours
- **[Workflow Examples](docs/WORKFLOW_EXAMPLES.md)** - Daily routines and best practices
- **[Troubleshooting](docs/TROUBLESHOOTING.md)** - Common issues and solutions
- **[Contributing](CONTRIBUTING.md)** - How to help

## Contributing

We welcome contributions! See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines. Good first issues are labeled - check the [issues page](https://github.com/ballred/obsidian-claude-pkm/issues?q=is%3Aissue+is%3Aopen+label%3A%22good+first+issue%22).

## License

MIT - Use this freely for your personal knowledge management journey.
