# ORCHESTRATOR.md - Software Domain

Extends [../../ORCHESTRATOR.md](../../ORCHESTRATOR.md) for software engineering tasks.

## Proportional Tracking & Git Isolation
Scale ceremony to task risk and parallelism:
- **Single sequential task (1-2 files, standard lane):** GitHub Issue and `git worktree` are optional **only if `<target-repo>` has a clean `git status`** (otherwise use an isolated `git worktree` so `git diff` and rollbacks never touch pre-existing local edits). Run directly (for trivial `<=15` line edits after user confirmation) or via `bin/run-worker --mode write --cwd <target-repo>`, then verify report, diff, and checks. On failure before retry/escalation, revert only the worker's changes cleanly.
- **Multi-task feature, parallel workers, or contract-first lane:** mandatory GitHub Issue (`gh`) + isolated `git worktree` per task:
  1. Confirm parallel tasks touch **completely disjoint files**.
  2. Record current `<base-branch>` (never hardcode `main`).
  3. Create worktree: `git worktree add -b agent/issue-<N> <worktree-path> <base-branch>`.
  4. Dispatch with `--cwd <worktree-path>` and `--mode write` (add `--no-sandbox` only with explicit user approval for OS/GUI/hardware/deps, typically `max_parallel: 1`).

## GitHub Issues & Decomposition (`gh`)
Owned strictly by the orchestrator (never workers).
- **Issue Body:** `Goal` (1-2 lines), optional `Context / Evidence`, `Contract / Interface` (for contract-first), `In-scope files`, optional `Read-only files`, `Acceptance criteria` (`- [ ]`), and `Verification` (`verify:` exit-code-0 commands).
- **Minimal Labels:** `type:feature|bug|chore`, optional `priority:high`, `source:customer|internal`, `area:<module>`, `tier:free_local|cheap|medium|strong`.
- **Decomposition:** if a task touches **>2-3 files/modules**, mixes pure logic with OS/UI glue, or cannot verify cleanly in one pass, split it into atomic sub-issues under a checklist parent epic (`- [ ] #N`, `depends on #M`). Run [../research/ORCHESTRATOR.md](../research/ORCHESTRATOR.md) first when exploring unfamiliar code or external libraries.

## Concrete Design Specs
Do not dump abstract acronyms (`SOLID`, `DDD`) into worker prompts. Translate design choices into **concrete file paths, public signatures, DTO/boundary types, and error contracts** inside the Issue, favoring KISS/YAGNI and minimal dependencies.

## Two Verification Lanes & Coverage Gate
Pick one explicit lane per task:
1. **Standard lane (wiring, config, docs, I/O wrappers, small edits):** provide exact exit-code-0 `verify:` commands (build, typecheck, lint, test, smoke check).
2. **Contract-first lane (bug fixes, non-trivial pure logic, critical invariants):**
   - Lock a 3-5 line `Contract / Interface` (signatures, inputs/outputs, errors) in the Issue.
   - On `agent/issue-<N>` inside the worktree, write (or dispatch) the failing test/repro, verify it fails, and **commit it on `agent/issue-<N>`** (`test: add contract tests for #N`), never on `<base-branch>`.
   - List the test file under `Read-only files`, dispatch the coder for implementation only, and confirm `git diff -- <read-only-files>` is empty afterward. Cover any extra edge cases noted by the worker before closing.

**Coverage gate:** enforce automated thresholds configured in `<target-repo>/AGENTS.md` and inspect `git diff` to ensure tests assert real behavior and boundary guards.

## Goal Loops (Optional)
Enable a runner's autonomous goal loop only when `supports_goal_loop: true` in `workers.local.yaml` and acceptance criteria are automatically verifiable. Exit once checks pass and diff is clean, or stop after 2 blocked attempts and escalate one tier.

## Review, Merge & Cleanup
1. Run `<agent-regia>/bin/verify-run --cwd <dir> --report /tmp/agent-regia/<project>/reports/<task>.yaml [--in-scope ...] [--read-only ...] [--cmd "<verify-cmd>" ...]` to validate the YAML report, scope, `Read-only files`, and real `verify:` exit codes deterministically.
2. Inspect `git status --short --untracked-files=all`, `git diff`, and any new untracked files for: (a) spec and contract compliance; (b) code/test quality and **caller tracing** of modified signatures (`blocking` vs `nit`).
3. When using a worktree/branch:
   - Commit verified changes on `agent/issue-<N>` (`Fixes #N`, or `Refs #N` if manual UI/hardware confirmation is pending).
   - Merge `agent/issue-<N>` into `<base-branch>` (open a PR instead when requested; stop and ask on merge conflicts).
   - Re-run `verify:` checks on `<base-branch>`.
   - Clean up: `git worktree remove <worktree-path> && git branch -d agent/issue-<N>` (use `--force` and `-D` for rollbacks).
4. Close the Issue only after automated checks and any required manual user verification pass.

## Refactoring Triggers
Workers handle micro-refactoring strictly inside in-scope files. Open a dedicated `type:chore` Issue for structural refactoring only when: (1) worker `notes` flag concrete coupling/duplication, (2) a small change spills past 3 files or breaks unrelated tests, or (3) reviewing at milestone end.
