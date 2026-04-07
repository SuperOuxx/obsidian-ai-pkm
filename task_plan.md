# Task Plan

## Goal
Make the project compatible with Codex in addition to its current Claude-centric setup, without breaking existing Claude usage.

## Phases
| Phase | Status | Notes |
|---|---|---|
| 1. Inspect current Claude-only assumptions | complete | Verified coupling in root docs, vault template, setup scripts, and GitHub Action |
| 2. Design Codex compatibility approach | complete | Chosen additive dual-support via `AGENTS.md` plus explicit mapping to existing `.claude/skills` workflows |
| 3. Implement template and docs updates | complete | Added Codex root/project context files and updated README, setup docs, and scripts |
| 4. Verify repository consistency | complete | Searched for new Codex references, fixed shell script line endings, and re-ran syntax checks |
| 5. Audit `.codex/*` functional compatibility | complete | Compared `.claude` vs `.codex`, checked local Codex CLI behavior, and verified support against official OpenAI Codex docs |
| 6. Convert Codex agents and rules to native formats | complete | Replaced copied markdown agents with `.toml` subagents, replaced markdown rules with `.rules` execpolicy files, and updated docs to match |
| 7. Nativeize Codex config, hooks, and persona/scripts flow | complete | Replaced `.codex/settings.json` with `config.toml` + `hooks.json`, removed fake Codex output-styles, repurposed `.codex/scripts` as hook helpers, and updated setup/docs accordingly |
| 8. Re-audit remaining Codex-native gaps | complete | Re-checked repo state against current official Codex docs and confirmed the remaining non-native area is skills discovery plus stale docs/setup that still point at `.codex/skills` |
| 9. Start Codex skills-path migration | complete | Switched template guidance and internal workflow specs to `.agents/skills` as the Codex-native path, while keeping fallback guidance for older vaults that still expose `skills/` or `.codex/skills` |
| 10. Update setup scripts for native Codex skills path | complete | Setup now provisions `.agents/skills` as the primary Codex path and keeps `.codex/skills` as a migration-era compatibility alias |
| 11. Audit `setup.sh` vs `setup.bat` parity | complete | Confirmed Windows batch setup still lags the shell script in mission templating, error handling, GitHub push flow, and daily-note mutation scope |
| 12. Bring `setup.bat` to shell-script parity | complete | Added batch-side mission templating, Claude init/git init result handling, current-branch push recovery, token-page prompt, and daily-note mutation gating; also fixed the shell script's `CLAUDE.md` mission placeholder target |
| 13. Add side-by-side Claude/Codex usage manual | complete | Added a dedicated Chinese markdown guide explaining how to operate both agents against the same vault, with entrypoints, task mapping, platform differences, and recommended usage modes |
| 14. Document Codex concept boundaries | complete | Added a dedicated markdown comparison for `AGENTS.md`, `.codex/agents/*.toml`, and `.agents/skills/*/SKILL.md`, based on official Codex docs |
| 15. Audit markdown docs for mojibake | complete | Scanned all repo markdown files for typical mojibake markers, confirmed actual corruption in `README.md` and `vault-template/skills/adopt/SKILL.md`, and repaired the damaged symbols with UTF-8 rewrites |
| 16. Add repository markdown mojibake check | complete | Added zero-dependency Python checker plus shell and batch wrappers so markdown corruption can be caught locally and later wired into CI |

## Decisions
- Prefer additive dual-support over renaming the project away from Claude.
- Focus first on setup flow, template files, and root documentation because they define compatibility expectations.
- Codex compatibility will be delivered through `AGENTS.md` files plus explicit mappings from Claude slash skills to Codex prompts that read the same `.claude/skills/*/SKILL.md` workflows.
- Shared skills now live in `vault-template/skills/`; installed vaults expose that directory through `.claude/skills` and `.codex/skills` links created by the setup scripts.
- Functional Codex support cannot be assumed from path-renamed copies of Claude config. Each `.codex/*` area must match Codex's native contract (`config.toml`, `hooks.json`, `.rules`, `.toml` subagents, `.agents/skills`, and `AGENTS.md`).
- Codex `.rules` should only carry command approval policy. Vault writing conventions belong in `AGENTS.md`, Claude markdown rules, or shared skills.
- Codex has no native scanned `output-styles` or auto-loaded `.codex/scripts` directory. Persona defaults belong in `config.toml`/`AGENTS.md`, and scripts only matter when `hooks.json` explicitly calls them.
- The remaining Codex-native gap is skills discovery: official Codex scans `.agents/skills`, not `.codex/skills`, so any repo-local skill guidance, setup links, and examples that still point at `.codex/skills` remain non-native.
- Because this checkout has `git config core.symlinks=false`, the repository should not rely on checked-in symlinks for `.agents/skills`; the migration must be expressed through setup-created links plus clear fallback behavior in the template during the transition.

## Errors Encountered
| Error | Attempt | Resolution |
|---|---|---|
| PowerShell path with spaces failed during file reads | 1 | Re-ran `Get-Content` with quoted paths |
| `bash -n scripts/setup.sh` failed on CRLF line endings | 1 | Converted `scripts/setup.sh` back to LF and re-ran syntax check successfully |
| Bulk text replacement introduced malformed lines in `vault-template/skills/upgrade/SKILL.md` | 1 | Repaired the affected sections with targeted edits and re-read the file |
| Codex compatibility claims were semantically plausible but not functionally verified | 1 | Audited local `.codex/*` contents against the installed Codex CLI and official OpenAI docs to identify unsupported areas |
