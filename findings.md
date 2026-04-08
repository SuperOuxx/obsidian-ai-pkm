# Findings - Environment Compatibility

## Environment Detection Protocol Snippet
To be included in SKILL.md files:

```markdown
### Environment Context Protocol

Identify the current environment:
1. **Detection**:
   - If tool is 'claude': `PRIMARY_CONTEXT = "CLAUDE.md"`
   - If tool is 'codex': `PRIMARY_CONTEXT = "AGENTS.md"`
2. **Read Priority**:
   - Prefer `PRIMARY_CONTEXT`. Fall back to the other if missing.
3. **Glob Patterns**:
   - Use `Projects/*/{CLAUDE,AGENTS}.md` to scan projects.
```

## Files to Modify
- `vault-template/skills/onboard/SKILL.md`
- `vault-template/skills/project/SKILL.md`
- `vault-template/skills/daily/SKILL.md`
- `vault-template/skills/weekly/SKILL.md`
- `vault-template/skills/monthly/SKILL.md`
- `vault-template/skills/goal-tracking/SKILL.md`
- `vault-template/skills/adopt/SKILL.md`
- `vault-template/skills/upgrade/SKILL.md`
- `vault-template/skills/review/SKILL.md`
