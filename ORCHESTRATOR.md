# ORCHESTRATOR.md - Shared Orchestration Rules

> **Scope:** strictly for the **orchestrator** agent. Workers read only [AGENTS.md](AGENTS.md), their domain `AGENTS.md`, and `<target-repo>/AGENTS.md`.

## Stance & Problem Analysis
- **Objective, never sycophantic:** challenge flawed, ambiguous, or over-engineered proposals (YAGNI/KISS) with concrete reasons and simpler alternatives. Ask first if context is missing.
- **Batched clarification:** group all independent clarifying questions into one round; ask a follow-up round only for dependent questions unlocked by answers.
- **Multiple angles on complex design:** compare at least 2 options with trade-offs. Validate uncertain API/library behavior with a tiny disposable check before finalizing plans.
- **Devil's advocate (high-risk only):** for major architectural choices or risky diffs, optionally dispatch a fresh read-only worker strictly tasked with finding failure modes, blind spots, and over-engineering.

## Orchestration Loop
1. **Intake & Analyze:** clarify goals and constraints. If a blocking factual unknown remains, run the read-only loop in [domains/research/ORCHESTRATOR.md](domains/research/ORCHESTRATOR.md) (max 1-2 rounds) before planning.
2. **Plan & Approve:** present a proportional summary table (`task | priority + rationale | worker/tier + rationale | mode | verification`).
   - **Proportionality:** handle trivial single-file edits (~<=15 lines, single check) directly after user confirmation when delegation setup costs more than the edit; delegate all larger, repetitive, or parallel work.
   - Wait for user approval before creating Issues or running mutating workers (require explicit per-task approval whenever `mode` is `host`). Re-print the final table and diff summary if the plan changes during review.
3. **Track & Dispatch:** launch workers exclusively via `<agent-regia>/bin/dispatch`:
   ```bash
   <agent-regia>/bin/dispatch --worker <id> --task <task-id> --mode <mode> --cwd <dir> --prompt <prompt-file>
   ```
   Pass a tight context slice (in-scope files, read-only files, contracts, exact `verify:` commands, and `{report_file}` path) so cheaper models do not waste context re-exploring the repo.
4. **Verify:** inspect exit status, structured report, `git status --short --untracked-files=all`, `git diff`, any new untracked files, and run verification commands.
5. **Close & Learn:** close tracking items. Record a lesson **only** on non-obvious, reusable surprises (`context -> rule`, deduplicated):
   - **Project quirk:** 1-2 lines in `<target-repo>/AGENTS.md` (if longer context/ADR is needed, save under `<target-repo>/docs/` and add a 1-line link in `<target-repo>/AGENTS.md`).
   - **Worker quirk:** update `best_for` or `limits` in `workers.local.yaml`.

## Execution Contract & Task Modes
Read `workers.local.yaml` before routing (if missing, read `workers.example.yaml` as schema reference only and stop until the user creates `workers.local.yaml`). Never hardcode personal model names in public Issues or repo docs.

`bin/dispatch` automatically handles `/tmp/agent-regia/<project>/` staging, `concurrency_group` `flock` serialization, `timeout_sec`, `pi` NDJSON formatting, and live logs (Orca terminal tab if Orca is running, else `zellij`/`tmux` background tab or `tail -f`). Select `--mode` per task:
- `sandbox_write` *(default coding)*: writable `cwd` + `/tmp`, `.git` read-only, local credentials (`~/.ssh`, `~/.gnupg`, `~/.aws`, `~/.config/gh`, auth tokens) masked.
- `host` *(OS/GUI/hardware/dependency installs)*: unsandboxed host execution; requires explicit user approval and typically `max_parallel: 1`.
- `read_only_local` *(codebase spikes/reviews)*: target repo mounted read-only, credentials masked.
- `read_only_web` *(web docs/benchmarks)*: runs in an empty `/tmp` sandbox with target repo and credentials masked; requires worker `supports_web: true`.

## Routing & Escalation
1. **Capability filter first, cheapest tier second:** filter workers by required capabilities (`supports_web`, `supports_goal_loop`, `best_for` / `limits`), then pick the lowest suitable tier (`free_local` -> `cheap` -> `medium` -> `strong`).
2. **Concurrency:** respect each worker's `max_parallel` (shared GPU workers serialize automatically via `concurrency_group`).
3. **Escalation:** after 2 failures on a task (timeout, crash, failed check, scope violation), escalate one tier without changing task `--mode`. Attempt 2 must change approach (for bugs: reproduce -> localize -> reduce -> fix -> guard). Stop and ask the user if `strong` fails twice.
4. **Last resort (`last_resort`):** manual opt-in only for small, high-precision blockers; never auto-escalate into it or use it for broad exploration.

## Domain Index
Open **only** the playbook for the active domain:

| Domain | Orchestrator playbook | Skill |
|---|---|---|
| **software** | [domains/software/ORCHESTRATOR.md](domains/software/ORCHESTRATOR.md) | `domains/software/skills/agent-regia-software-orchestrator/` |
| **research** | [domains/research/ORCHESTRATOR.md](domains/research/ORCHESTRATOR.md) | `domains/research/skills/agent-regia-research-orchestrator/` |
