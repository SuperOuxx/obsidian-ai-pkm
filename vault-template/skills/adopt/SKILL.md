---
name: adopt
description: Scaffold the PKM system onto an existing Obsidian vault. Scans your vault structure, maps folders interactively, and generates configuration - no template required.
allowed-tools: Read, Write, Edit, Glob, Grep, Bash, AskUserQuestion
model: sonnet
user-invocable: true
---

# Adopt Skill

Bring Your Own Vault (BYOV) - install the Claude PKM system onto an existing Obsidian vault.

## Usage

```
/adopt    # Run from the root of your existing Obsidian vault
```

### Environment Context Protocol

Identify the current environment:
1. **Detection**:
   - If tool is 'claude': `PRIMARY_CONTEXT = "CLAUDE.md"`
   - If tool is 'codex': `PRIMARY_CONTEXT = "AGENTS.md"`
2. **Read Priority**:
   - Prefer `PRIMARY_CONTEXT`. Fall back to the other if missing.
3. **Glob Patterns**:
   - Use `Projects/*/{CLAUDE,AGENTS}.md` to scan projects.

## When to Use

- You have an existing Obsidian vault and want to add the Claude PKM system
- You don't want to start from the vault template
- You want to keep your current folder structure

## Phase 1: Scan Vault Structure

Analyze the existing vault to understand its organization.

### Steps

1. **List top-level directories** using `ls`, excluding system dirs (`.obsidian`, `.git`, `.claude`, `.trash`, `.claude-plugin`)

2. **For each directory**, gather signals:
   - Count `.md` files (using Glob)
   - Check for date-named files (`YYYY-MM-DD*.md`) - indicates daily notes
   - Grep for goal/review/template keywords in filenames and content
   - Check for existing `CLAUDE.md` or `AGENTS.md` in subdirs - indicates projects

3. **Detect organization method** based on signals:
   - **PARA**: Folders named Projects, Areas, Resources, Archives
   - **Zettelkasten**: Numeric-prefixed notes, heavy wiki-linking, flat structure
   - **Johnny Decimal**: `00-09`, `10-19` style folder names
   - **LYT (Linking Your Thinking)**: Folders named Atlas, Calendar, Cards, Extras, Sources
   - **Flat**: Few folders, most files at root
   - **Custom**: None of the above patterns match

4. **Present findings** to the user:
   ```
   Vault scan complete!

   Found 342 notes across 8 folders:
     Daily/           -> 180 notes (date-named - likely daily notes)
     Projects/        -> 45 notes (has CLAUDE.md files - likely projects)
     Goals/           -> 12 notes (contains goal keywords)
     Templates/       -> 8 notes (contains template keywords)
     Archive/         -> 67 notes
     Inbox/           -> 15 notes
     Resources/       -> 10 notes
     Meeting Notes/   -> 5 notes

   Detected method: PARA-like structure
   ```

## Phase 2: Map Folders to Roles

Use AskUserQuestion to confirm or correct the detected mappings.

### Roles to Map

Each role maps a PKM function to a folder in the user's vault:

| Role | Purpose | Detection Signal |
|------|---------|-----------------|
| Daily Notes | Daily journal entries | Date-named files (`YYYY-MM-DD`) |
| Goals | Goal cascade (3-year -> weekly) | Files with goal/review keywords |
| Projects | Active projects | Subdirs with CLAUDE.md or project keywords |
| Templates | Reusable note structures | Files with template keywords or in Templates/ |
| Archives | Completed/inactive content | Folder named Archive(s) or with old dates |
| Inbox | Uncategorized captures | Folder named Inbox, or files tagged #inbox |

### Interactive Mapping

For each role, ask the user to confirm or correct:

**Question format (use AskUserQuestion):**
- "Which folder holds your **daily notes**?"
- Options: detected candidate(s), "I don't have one (create it)", "Skip - I don't use this"
- For optional roles (Inbox), include "Skip" as a default

**Edge cases:**
- **Existing CLAUDE.md or AGENTS.md at root**: Ask the user - back up as `.backup` or merge content
- **No candidate for a role**: Offer to create the folder
- **Multiple candidates**: Present all and let the user choose

### Save Mappings

Store the folder mapping for use in later phases:
```
dailyNotes -> "Daily"
goals -> "Goals"
projects -> "Projects"
templates -> "Templates"
archives -> "Archive"
inbox -> "Inbox"     (or null if skipped)
```

## Phase 3: Personalize Preferences

Ask the same 4 questions as `/onboard`:

**Question 1: Your name**
- "What should I call you?"
- Used for personalized prompts and greetings

**Question 2: Preferred review day**
- "What day do you prefer for your weekly review?"
- Options: Sunday (Recommended), Saturday, Monday, Friday
- Used by `/review` auto-detection and session-init nudges

**Question 3: Primary goal areas**
- "Which areas are most important to you right now? (Pick 2-4)"
- Options: Career & Professional, Health & Wellness, Relationships, Personal Growth
- Also offer: Financial, Creativity & Fun, Learning, Other
- multiSelect: true
- Used to customize goal template suggestions

**Question 4: Work style**
- "How do you prefer Claude to interact?"
- Options: Direct and concise (Recommended), Coaching and challenging, Detailed and thorough, Minimal - just do the task
- Sets output style preference

## Phase 4: Generate Configuration

### 4a. Write Codex native config

Write `.codex/config.toml` with project defaults:

```toml
approval_policy = "on-request"
sandbox_mode = "workspace-write"
personality = "pragmatic"

[features]
codex_hooks = true
```

Write `.codex/hooks.json` with native Codex hook registration pointing at `.codex/scripts/session-context.sh` and `.codex/scripts/skill-discovery.sh`.

### 4b. Write root context files

Generate root `CLAUDE.md` and `AGENTS.md` files that describe the user's **actual** vault structure.
- Follow the template format but adapt Directory Structure to their actual folder names.
- Map goal areas to the System Purpose section.
- Include the standard skills table.

If the user had existing context files, merge their content carefully.

### 4c. Write `vault-config.json`

Write `vault-config.json` in the vault root:
```json
{
  "name": "User's name",
  "reviewDay": "Sunday",
  "goalAreas": ["Career & Professional", "Health & Wellness"],
  "workStyle": "Direct and concise",
  "setupDate": "2026-02-17",
  "version": "3.1",
  "adoptedVault": true,
  "folderMapping": {
    "dailyNotes": "Daily",
    "goals": "Goals",
    "projects": "Projects",
    "templates": "Templates",
    "archives": "Archive",
    "inbox": "Inbox"
  }
}
```

### 4d. Record Folder Mapping

Write or update `CLAUDE.local.md` with the adopted folder mapping for reference:
```markdown
## Environment Overrides

These mappings document how the adopted vault differs from the default template:

<!--
Reference them when customizing scripts or templates:
-->
DAILY_NOTES_DIR={mapped daily notes folder}
GOALS_DIR={mapped goals folder}
PROJECTS_DIR={mapped projects folder}
TEMPLATES_DIR={mapped templates folder}
INBOX_DIR={mapped inbox folder}
ARCHIVES_DIR={mapped archives folder}
```

For Codex, keep the canonical folder mapping in `vault-config.json`. If hook helper scripts need to respect non-default folder names, update `.codex/scripts/*.sh` to read `vault-config.json` rather than creating a second source of truth.

## Phase 5: Scaffold Missing Pieces

Check what's missing and offer to create it. **Always ask before creating.**

### 5a. Goal Cascade Files

If the goals folder is empty or newly created:
- "Your goals folder is empty. Want me to create the goal cascade? (3-year vision, yearly goals, monthly goals, weekly review)"
- If yes: copy the standard templates, adapting paths to the user's folder names
- If no: skip

### 5b. Templates

If the templates folder is empty or newly created:
- "Want me to add standard templates? (Daily, Weekly Review, Project)"
- If yes: copy templates, adapting internal links to the user's folder names
- If no: skip

### 5c. CLAUDE.local.md.template

If `CLAUDE.local.md.template` doesn't exist:
- Copy it from the standard template
- Adapt any folder references

### 5d. Agent Config Directories

Ensure these directories exist (create silently):
- `.claude/skills/` and `.agents/skills/` as links to the shared `skills/` directory
- `.claude/rules/` and `.codex/rules/`
- `.claude/hooks/`
- `.claude/agents/` and `.codex/agents/`
- `.codex/scripts/`

Ensure these Codex native files exist:
- `.codex/config.toml`
- `.codex/hooks.json`

Copy standard Claude rule files if `.claude/rules/` is empty:
- `markdown-standards.md`
- `productivity-workflow.md`
- `project-management.md`
- `task-tracking.md`

Copy standard Codex execpolicy files if `.codex/rules/` is empty:
- `default.rules`
- `vault-safety.rules`

Copy standard Codex subagents if `.codex/agents/` is empty:
- `goal-aligner.toml`
- `weekly-reviewer.toml`
- `note-organizer.toml`
- `inbox-processor.toml`

## Phase 6: Verify & Next Steps

### 6a. Validation

Run quick checks:
- `vault-config.json` is valid JSON (read it back)
- All mapped folders exist
- `CLAUDE.md` is present and non-empty
- `.codex/config.toml` and `.codex/hooks.json` are present

### 6b. Summary

Present a summary:
```
Adoption complete!

Vault: /path/to/vault
Method: PARA-like (preserved your existing structure)
Mapped folders:
  Daily Notes -> Daily/
  Goals       -> Goals/
  Projects    -> Projects/
  Templates   -> Templates/
  Archives    -> Archive/
  Inbox       -> Inbox/

Created:
  - CLAUDE.md (vault context)
  - vault-config.json (preferences)
  - .codex/config.toml and .codex/hooks.json (Codex native config)
  - Goal cascade files (4 files)
  - Standard templates (3 files)

Your vault structure is unchanged - only configuration files were added.
```

### 6c. Next Steps

Suggest what to do next:
- "Try `/daily` to create today's note using your vault's structure"
- "Try `/review` for a guided weekly review"
- "Run `/push` to commit these changes to git"
- "Edit `CLAUDE.local.md` for private preferences (not committed to git)"

## Error Handling

- **Not in a vault**: If no `.obsidian` directory found, warn: "This doesn't look like an Obsidian vault. Continue anyway?"
- **Already adopted**: If `vault-config.json` exists with `adoptedVault: true`, ask: "This vault was already adopted. Re-run adoption? (This will regenerate config files.)"
- **Permission errors**: If `.claude/` or `.codex/` can't be written, suggest checking permissions
- **Empty vault**: If no `.md` files found, suggest using `/onboard` with the template instead

## Integration

Works with:
- `/onboard` - adopt replaces onboard for existing vaults
- `/daily` - uses mapped daily notes folder
- `/weekly` - uses mapped goals folder
- `/review` - respects adopted vault structure
- `/push` - commits adoption changes
- Codex hook helper scripts should read `vault-config.json` if folder names differ from the template defaults

