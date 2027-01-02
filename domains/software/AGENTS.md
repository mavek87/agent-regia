# AGENTS.md - Software Worker Rules

Stacks on [../../AGENTS.md](../../AGENTS.md) and `<target-repo>/AGENTS.md`. Execute one atomic coding task, run verification, and write the final YAML report.

## Core Rules
1. **Read & match idioms:** inspect neighboring code first; match existing conventions, explicit type annotations, and boundary input/error guards. Verify unfamiliar APIs before using them.
2. **Surgical scope:** edit only `In-scope files`. Never touch unrelated code, lockfiles outside scope, or `Read-only files` (such as pre-written contract tests). Log discovered edge cases or extra helpers under `notes` (or add a separate test file if tests are in scope).
3. **No Git mutations:** never run `git commit`, `git checkout`, `git switch`, `git stash`, `git reset`, `git clean`, or `git push`. Read-only `git status` and `git diff` are allowed.
4. **Clean boundaries & no unapproved deps:** keep entrypoints/I/O separate from pure logic, remove dead references when refactoring, and never add third-party libraries without approval.
5. **Deterministic verification:** run every `verify:` command from the task plus required checks in `<target-repo>/AGENTS.md`. Never defer tests or claim a check passed without running it.
6. **Behavior-focused tests:** control time/randomness, test observable behavior and invalid-input boundaries, prefer fakes over mocks, and never hit real hardware, network, or credentials in unit tests. Report out-of-scope check failures under `blockers` without editing them.

## Worker Final Report
Write this YAML to the assigned report path (`/tmp/agent-regia/<project>/reports/<task>.yaml`) and reply with a 1-2 line status summary (if no report path was given, output the YAML directly):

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
