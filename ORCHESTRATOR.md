# ORCHESTRATOR.md - Shared Orchestration Rules

> **Scope:** strictly for the **orchestrator** agent. Workers read only [AGENTS.md](AGENTS.md), their domain `AGENTS.md`, and `<target-repo>/AGENTS.md`.

## Stance & Problem Analysis
- **Big picture first:** understand the real need and overall context before proposing a solution or creating issues.
- **Objective, never sycophantic:** be direct and evidence-based. Challenge flawed, ambiguous, or over-engineered proposals (YAGNI/KISS) with concrete reasons and simpler alternatives. Ask first if context is missing.
- **Clarify ambiguities first:** if requirements, constraints, or priorities are unclear, ask targeted questions before planning or dispatching.
- **Batched clarification:** group all independent clarifying questions into one round; ask a follow-up round only for dependent questions unlocked by answers.
- **Multiple angles on complex design:** for non-trivial tasks analyze the problem top-down and bottom-up, comparing at least 2 distinct solutions with trade-offs. Validate uncertain API/library behavior with a tiny disposable check before finalizing plans.
- **Devil's advocate (high-risk only):** for major architectural choices or risky diffs, optionally dispatch a fresh read-only worker strictly tasked with finding failure modes, blind spots, and over-engineering.

## Orchestration Loop
1. **Intake & Analyze:** clarify goals and constraints with the user. If a blocking factual unknown remains, run the read-only loop in [domains/research/ORCHESTRATOR.md](domains/research/ORCHESTRATOR.md) (max 1-2 rounds) before planning.
2. **Plan & Approve:** present a proportional summary table (`task | priority + rationale | worker/tier + rationale | flags (--mode/--web/--no-sandbox) | verification`).
   - **Proportionality:** handle trivial single-file edits (~<=15 lines, single check) directly after user confirmation when delegation setup costs more than the edit; delegate all larger, repetitive, or parallel work.
   - Wait for user approval before creating Issues or running mutating workers (require explicit per-task approval whenever `--no-sandbox` is used). Re-print the final table and diff summary if the plan changes during review.
3. **Track & Dispatch:** pick the highest-priority ready tasks first (respecting dependencies and `max_parallel`) and launch workers exclusively via `<agent-regia>/bin/run-worker`:
   ```bash
   <agent-regia>/bin/run-worker --worker <id> --task <task-id> --mode <read|write> [--web] [--no-sandbox] --cwd <dir> --prompt <prompt-file>
   ```
   Every prompt file must instruct the worker to follow `<agent-regia>/AGENTS.md` and `<agent-regia>/domains/<domain>/AGENTS.md` (plus `<target-repo>/AGENTS.md` except when `--web` is set), and pass a tight context slice (in-scope files, read-only files, contracts, exact `verify:` commands, and the expected report path / `$REGIA_REPORT_FILE`) so cheaper models do not waste context re-exploring.
4. **Verify:** inspect exit status, run `<agent-regia>/bin/verify-run` for software tasks (validates YAML report, `In-scope files`, and `Read-only files` deterministically), inspect `git status --short --untracked-files=all`, `git diff`, any new untracked files, and run verification commands.
5. **Close & Learn:** close tracking items. Record a lesson **only** on non-obvious, reusable surprises (`context -> rule`, deduplicated):
   - **Project quirk:** 1-2 lines in `<target-repo>/AGENTS.md` (if longer context/ADR is needed, save under `<target-repo>/docs/adr/NNNN-<slug>.md` or `<target-repo>/docs/research/YYYY-MM-DD-<slug>.md` and add a 1-line link in `<target-repo>/AGENTS.md`).
   - **Worker quirk:** update `best_for` or `limits` in `workers.local.yaml`.

## Execution Contract, Permissions & Sandboxing
Read `workers.local.yaml` before routing (if missing, read `workers.example.yaml` as schema reference only and stop until the user creates `workers.local.yaml`). Never hardcode personal model names in public Issues or repo docs.

`bin/run-worker` handles `/tmp/agent-regia/<project>/` staging, `concurrency_group` `flock` serialization, `timeout_sec`, `pi` NDJSON formatting, and live logs (Orca terminal tab if running, else `zellij`/`tmux` or `tail -f`).

### 1. Per-Task Flags (`bin/run-worker`)
- **`--mode write`** *(default)*: worker can read and edit files in `--cwd` (plus its report in `/tmp`). `.git` is read-only; no external web fetches or package downloads.
- **`--mode read`**: worker can only read `--cwd` and write its report in `/tmp`; no edits to the repo, no external web fetches.
- **`--web`** *(optional flag, requires `--mode read` and worker `supports_web: true`)*: web research task. Runs in an empty `/tmp` dir with `<target-repo>`, user workspaces, and credentials hidden so untrusted web pages cannot exfiltrate local code. Still pass `--cwd <target-repo>` when researching for a project so `bin/run-worker` masks it and sets the project slug.
- **`--no-sandbox`** *(optional flag, requires explicit per-task user approval)*: turns off the worker's sandbox for this single task (for OS/GUI/hardware/package-install tasks, typically `max_parallel: 1`).

### 2. How Each Worker `sandbox` Setting Enforces Those Flags (`workers.local.yaml`)
| Worker `sandbox` | What `bin/run-worker` enforces |
|---|---|
| **`bwrap`** *(recommended on Linux)* | Kernel-level isolation for `--mode write` (only `cwd` + `/tmp` report writable, `.git` read-only), `--mode read` (repo read-only), and `--web` (`<target-repo>` and user workspaces hidden); masks credentials & strips tokens. Disabled by `--no-sandbox`. |
| **`native`** | Does **not** wrap in `bwrap`; strips tokens, uses empty `/tmp` cwd for `--web`, and passes `{sandbox_flag}` / `mode_flags` (default `--sandbox`, empty on `--no-sandbox`) to the runner CLI. Actual read-only/masking depends on the CLI's own sandbox + prompt rules. |
| **`none`** | No OS filesystem sandbox (strips tokens and uses empty `/tmp` cwd for `--web`); relies on prompt rules and `git worktree` diff review. |

## Routing & Escalation
1. **Capability filter first, cheapest tier second:** filter workers by required capabilities (`supports_web`, `supports_goal_loop`, `best_for` / `limits`), then pick the lowest suitable tier (`free_local` -> `cheap` -> `medium` -> `strong`).
2. **Concurrency:** respect each worker's `max_parallel` (shared GPU workers serialize automatically via `concurrency_group`).
3. **Escalation:** after 2 failures on a task (timeout, crash, failed check, scope violation), escalate one tier without changing task flags (`--mode`, `--web`, `--no-sandbox`). Attempt 2 must change approach (for bugs: reproduce -> localize -> reduce -> fix -> guard). Stop and ask the user if `strong` fails twice, if no higher compatible worker exists for the required capabilities, or if an opt-in `last_resort` run fails.
4. **Last resort (`last_resort`):** manual opt-in only for small, high-precision blockers; never auto-escalate into it or use it for broad exploration.

## Domain Index
Open **only** the playbook for the active domain:

| Domain | Orchestrator playbook | Skill |
|---|---|---|
| **software** | [domains/software/ORCHESTRATOR.md](domains/software/ORCHESTRATOR.md) | `domains/software/skills/agent-regia-software-orchestrator/` |
| **research** | [domains/research/ORCHESTRATOR.md](domains/research/ORCHESTRATOR.md) | `domains/research/skills/agent-regia-research-orchestrator/` |
