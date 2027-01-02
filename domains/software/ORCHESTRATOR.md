# ORCHESTRATOR.md - Software Domain

Extends [../../ORCHESTRATOR.md](../../ORCHESTRATOR.md) for software engineering projects.

## GitHub Issues & Task Decomposition
The orchestrator directly owns GitHub Issues and breaking down oversized tasks into atomic sub-issues via `gh`.
Follow [github-workflow.md](github-workflow.md) for issue format, labels, Parent/Sub-issue decomposition, and closing rules.

## Architectural Guidance (Planning & Review)
Apply these principles when designing Issues, reviewing diffs, and scoping refactors. **Translate them into concrete files, signatures, and boundaries inside the Issue** instead of dumping abstract acronyms into worker prompts:
- **KISS & YAGNI:** choose the simplest working solution; avoid speculative abstractions.
- **Minimal dependencies:** prefer a few lines of code over adding a new library.
- **Layer separation & boundary models:** separate layers (entrypoint/API -> logic/service -> data/infra) and use DTOs/schemas at boundaries instead of leaking persistence/internal models.
- **Minimal visibility:** keep exports and visibility minimal.
- **Domain-specific errors & observability:** prefer meaningful domain errors and log error states / key decision branches (not pure helpers).
- **SOLID, Composition over Inheritance, DDD, Design Patterns:** apply only when complexity genuinely justifies them (especially DIP for testability and balancing OCP with YAGNI).

## Two Verification Lanes & Coverage Gate
Do not rely on vague "write tests / use TDD" prompts. Pick one explicit lane per Issue:
1. **Standard lane (trivial edits, wiring, I/O wrappers, config, docs):** specify concrete exit-code-0 `verify:` commands in the Issue (build, typecheck, lint, CLI smoke check, or existing test suite). No separate test-writer step needed.
2. **Contract-first lane (bug fixes, non-trivial pure logic, critical invariants):**
   - Lock a 3-5 line `Contract / Interface` (public signature, inputs/outputs, expected errors) in the Issue.
   - Create the worktree and branch `agent/issue-<N>` from `<base-branch>`.
   - Write (or dispatch a test-author step to write) the failing test/repro **inside the worktree**, confirm it fails, and **commit it on `agent/issue-<N>`** (e.g. `test: add contract tests for #N`) before launching the coder. Never commit failing tests to `<base-branch>`.
   - Mark the test file under `Read-only files` in the Issue so the coder cannot modify it to cheat.
   - Hand only the implementation to the coder; on completion, confirm `git diff -- <read-only-files>` is empty and `git diff` shows only the worker's implementation. If the worker flags newly discovered edge cases or added helpers in `notes` (or writes a separate test file), review and cover them before closing.

**Coverage gate:** enforce high coverage deterministically via the target repo's check commands (e.g. `pytest --cov --cov-fail-under=X`, coverage thresholds in `<target-repo>/AGENTS.md`), and inspect test assertions in `git diff` so line coverage is backed by real observable-behavior and boundary-guard assertions.

## Software Routing by Tier
Use the workers defined in `../../workers.local.yaml`:
- `free_local`: small refactors, pure helpers, deterministic unit tests, docstrings, targeted single-file fixes.
- `cheap`: CLI/process wrappers, simple logic across 1-2 files, checklists, guided smoke tests, small UI pieces.
- `medium`: OS/system integrations, external APIs, isolated technical tasks with practical constraints.
- `strong`: architecture, new feature design, concurrency, subtle bugs, final review/merge.
- `last_resort`: only small, high-precision tasks or blockers other tiers failed to solve.

## Git Isolation & Parallel Execution
Remember: a `git worktree` isolates files and build/test artifacts, **not** the host OS or `.git` metadata. Pair worktrees with `permission_mode` from `workers.local.yaml` (`sandbox_auto` default; `allowlist`/`supervised` for OS/GUI/hardware/deps tasks, typically `max_parallel: 1`).

1. Before dispatching mutating workers (mandatory when running in parallel):
   - Verify tasks touch **completely disjoint files** and respect `max_parallel`.
   - Record the current `<base-branch>` (never hardcode `main`; merge back into whichever branch work started from, e.g. `main`, `develop`, or a release branch).
   - Create one isolated worktree and temp branch per task: `git worktree add -b agent/issue-<N> <worktree-path> <base-branch>` (if not already created in the Contract-first lane).
   - Run `mkdir -p /tmp/agent-regia/<project>/prompts /tmp/agent-regia/<project>/reports /tmp/agent-regia/<project>/logs` before invoking `command_template`.
   - Launch the worker with `cwd = <worktree-path>` and pass a concise context slice (relevant files, interfaces, `Read-only files`, `verify:` commands).
2. Workers must never run state-changing Git commands.
3. On completion:
   - Read the canonical YAML report (`/tmp/agent-regia/<project>/reports/issue-<N>.yaml` when requested).
   - Review `git status --short --untracked-files=all` and `git diff` (plus any new untracked files) in two stages: (1) spec compliance (contract, scope, `git diff -- <read-only-files>` empty, checks pass), then (2) code quality (readability, edge cases, real test assertions). Label findings `blocking` vs `nit/optional`; for complex or high-risk diffs, optionally dispatch a separate read-only devil's advocate reviewer (fresh context) to hunt for flaws and blind spots.
   - Stage and commit the verified changes inside the worktree on `agent/issue-<N>` (`Fixes #N`, or `Refs #N` if manual verification is still pending) **before** merging.
   - Merge `agent/issue-<N>` back into `<base-branch>` (open a PR instead only when desired for high-risk changes, human review gates, or team repos). If an unexpected merge conflict occurs, stop and ask the user instead of force-resolving.
   - Re-run the `verify:` checks on `<base-branch>` after the merge before closing the Issue.
   - Remove the worktree and temp branch (`git worktree remove <worktree-path> && git branch -d agent/issue-<N>`). On failure, abandonment, or when the user asks to discard/restart cleanly, the **orchestrator** performs the rollback (`git worktree remove --force <worktree-path> && git branch -D agent/issue-<N>`).

## Goal Loops (Optional)
- Use a runner's autonomous goal loop (e.g. `/goal`) **only** when:
  1. the selected worker has `supports_goal_loop: true` in `workers.local.yaml`;
  2. the task is medium/high complexity with automatically verifiable acceptance criteria (tests, build, or lint).
- Avoid goal loops on trivial edits, `last_resort` low-quota workers, or weak local models where retrying blindly wastes tokens or stalls.
- Always specify a clear exit condition: stop once checks are green and diff is clean, **or** stop and report if blocked/out-of-scope after 2 attempts (then escalate one tier).

## Definition of Done (Before Closing the Issue)
1. The worker respected scope, `Read-only files`, Git ban, and [AGENTS.md](AGENTS.md) + `<target-repo>/AGENTS.md`.
2. Target project `verify:` commands, build/typecheck/lint, tests, and coverage gate (if configured) are green, with `git diff` inspected.
3. For visual, hardware, or live system changes, manual verification is confirmed by the user.
4. Verified change merged into `<base-branch>` with `Fixes #N` (or PR opened/merged when requested), worktree cleaned up, and Issue closed.

## Refactoring Triggers
- **Micro-refactoring:** handled by the worker strictly within in-scope files while keeping checks green.
- **Structural refactoring:** owned by the orchestrator as a dedicated `type:chore` Issue (explicit in-scope files, behavior unchanged, tests green). Open one only on concrete triggers:
  1. a worker flags duplication, oversized units, or tight coupling in its YAML report `notes`;
  2. a small change starts touching more than 3 files or breaking unrelated tests;
  3. periodic review at the end of a milestone or epic.
