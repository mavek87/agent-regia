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
Follow the verification, commit, merge, post-merge check, and worktree cleanup sequence in [ORCHESTRATOR.md](ORCHESTRATOR.md#git-isolation--parallel-execution) (single source of truth).
GitHub-specific rules:
- Use `Fixes #N` in the commit message when auto-closing is safe; use `Refs #N` and keep the Issue open if visual UI, hardware, or live OS verification is still pending user confirmation.
- Close the Issue (`gh issue close` if needed) only after post-merge verification and any required manual confirmation pass.
- Record any lasting architectural decision in `docs/adr/NNNN-title.md` with a 1-line link from `<target-repo>/AGENTS.md`.
