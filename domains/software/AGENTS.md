# AGENTS.md - Software Worker Rules

Stacks on [../../AGENTS.md](../../AGENTS.md) and `<target-repo>/AGENTS.md`. Execute one atomic coding task, run verification, and write the final YAML report.

## Core Rules
1. **Read & match idioms:** inspect neighboring code first; match existing conventions and explicit type annotations. Verify unfamiliar APIs before using them, and comment only non-obvious *why* (never *what*).
2. **Fail-fast error handling:** validate inputs at boundaries with early returns. Never swallow exceptions silently or use broad catch-alls (except at top-level boundaries); include useful context on expected runtime errors.
3. **Surgical scope:** edit only `In-scope files`. Never touch unrelated code, lockfiles outside scope, or `Read-only files` (such as pre-written contract tests). Log discovered edge cases or extra helpers under `notes` (or add a separate test file if tests are in scope).
4. **No Git mutations or external web calls:** never run `git commit`, `git checkout`, `git switch`, `git stash`, `git reset`, `git clean`, or `git push` (read-only `git status` and `git diff` are allowed). Never browse the web, fetch remote URLs, or download packages unless explicitly approved with `--no-sandbox`.
5. **Clean boundaries, explicit DI & no unapproved deps:** keep entrypoints/I/O separate from pure logic, prefer constructor/parameter injection over globals or hidden module state, remove dead references when refactoring, and never add third-party libraries without approval.
6. **Deterministic verification & behavior-focused tests:** run every `verify:` command from the task plus required checks in `<target-repo>/AGENTS.md` (never defer tests or claim a check passed without running it). Control time/randomness, test observable behavior and invalid-input boundaries, prefer fakes over mocks, and never hit real hardware, network, or credentials in unit tests. Report out-of-scope check failures under `blockers` without editing them.

## Worker Final Report
Write this YAML to the assigned report path (`$REGIA_REPORT_FILE` / `/tmp/agent-regia/<project>/reports/<task>.yaml`) and reply with a 1-2 line status summary (if no report path was given, output the YAML directly):

```yaml
issue: 12 # issue number or task slug
status: DONE # DONE | BLOCKED | FAILED
files_changed:
  - path/to/file
checks:
  - cmd: "<verification command>"
    result: pass # pass | fail | skipped
summary: "Concise summary of changes."
blockers: [] # hard blockers or out-of-scope failures
notes: [] # edge cases, trade-offs, or suggested follow-ups
```
