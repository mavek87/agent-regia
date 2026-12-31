# GitHub Workflow (Issues & Decomposition)

Owned exclusively by the **orchestrator** (and the user) via the `gh` CLI.
Workers do **not** create, close, or label issues.

## 1. Issue Format
Every actionable task is a single GitHub Issue with:
- **Title:** short and imperative (e.g. `Add disconnect-triggered hotkey rescan`).
- **Body:**
  - `Goal`: 1-2 sentences describing the outcome.
  - `Context / Evidence` *(optional, for bugs or investigations)*: reproduction steps, logs, or confirmed root cause.
  - `Contract / Interface` *(required for contract-first lane)*: 3-5 lines locking public signature, inputs/outputs, and expected errors.
  - `In-scope files`: explicit list of files/modules to touch (disjoint from parallel tasks).
  - `Read-only files` *(optional)*: files the worker must not modify (e.g. pre-written contract-first tests).
  - `Acceptance criteria`: verifiable checkboxes (`- [ ] ...`).
  - `Verification` (`verify:`): exact exit-code-0 build/typecheck/lint/test/coverage/smoke commands expected.

## 2. Minimal Labels
Keep labels small and consistent (never hardcode personal model names in public repos):
- `type:feature`, `type:bug`, `type:chore`
- `priority:high` *(optional, for urgent/production blockers)*
- `source:customer`, `source:internal` *(optional, when tracking user reports vs internal findings)*
- `area:<module>` *(optional)*
- `tier:free_local`, `tier:cheap`, `tier:medium`, `tier:strong` *(optional)*

## 3. Decomposing Large Tasks (Parent + Sub-issues)
Before assigning any issue, check its size:
- If an issue touches **more than 2-3 files/modules**, mixes pure logic with OS/UI glue, or cannot be verified cleanly in one pass, **do not assign it to a worker**.
- Instead:
  1. Create 2-N atomic sub-issues with disjoint in-scope files and clear acceptance criteria.
  2. Turn the original issue into a tracking/epic issue listing them as a checklist (`- [ ] #<num>`) with ordering notes (`depends on #N`).
  3. Close the parent issue only when all sub-issues are closed.
- **Exception (unknown territory):** if decomposition requires exploring unfamiliar code, comparing libraries, or checking external docs, run the read-only loop in [../research/ORCHESTRATOR.md](../research/ORCHESTRATOR.md) first, then split the sub-issues using its verified brief.

## 4. Closing Flow
1. Wait for the worker's native completion notification or process exit code (or abort on `timeout_sec`; do not poll logs with `tail -f`).
2. Read the canonical YAML report (`/tmp/agent-regia/<project>/reports/issue-<N>.yaml` when requested, otherwise final message), inspect `git status --short` and `git diff` (catching untracked files, verifying scope, and confirming `git diff -- <read-only-files>` is empty), review any `notes` about extra edge cases/helpers, and confirm all `verify:` checks pass.
3. If changes affect visual UI, hardware, or live OS behavior, keep the Issue open until the user confirms.
4. Once verified, stage and commit the worker's changes on `agent/issue-<N>` inside the worktree (`Fixes #N`), merge `agent/issue-<N>` back into `<base-branch>` (or open a PR when requested for high-risk/team workflows), remove the worktree and temp branch, ensure the Issue is closed (`gh issue close` if needed), and record any lasting architectural decision in `docs/adr/NNNN-title.md` with a 1-line link from `<target-repo>/AGENTS.md`.
