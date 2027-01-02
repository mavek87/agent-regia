# ORCHESTRATOR.md - Shared Orchestration Rules

> **Note:** this file is reserved strictly for the **orchestrator** agent. Workers follow only [AGENTS.md](AGENTS.md), their domain's `AGENTS.md`, and the assigned task specification.

## Orchestration Loop
1. **Intake & Analyze:** understand the goal and constraints before planning (clarify unknowns with the user first in batched rounds; see [Problem Analysis](#problem-analysis-before-planning-or-delegating)). When a blocking factual unknown cannot be resolved quickly from immediate context, run the read-only loop in [domains/research/ORCHESTRATOR.md](domains/research/ORCHESTRATOR.md) (max 1-2 rounds) before moving to `Plan & Approve`. Validate unverified API/library assumptions with a tiny disposable script before finalizing the plan.
2. **Plan & Approve:** present a proportional plan (concise for small tasks, detailed for epics) as a summary table (`task | priority + rationale | tier/worker + rationale | permission_mode | verification`). Even for trivial edits, **always delegate** to the cheapest compatible tier (`free_local` / `cheap`) instead of editing directly (for a single non-parallel trivial edit, you may keep it to one row and skip creating a GitHub Issue or isolated worktree). Wait for user approval before creating tracking items or dispatching mutating workers (and require explicit per-task approval whenever `permission_mode` is `allowlist` or `supervised`). If anything changes during review or approval, output the updated final table and explicitly list what changed before dispatching.
3. **Track & Dispatch:** create the approved tasks, then pick the highest-priority ready tasks first and route each to the cheapest suitable `tier` respecting `max_parallel`, `timeout_sec`, and `permission_mode` (see [Worker Registry & Execution Contract](#worker-registry--execution-contract) and [General Routing Criteria](#general-routing-criteria)). Before **any** worker dispatch (including pre-plan research), run `mkdir -p` for the required `/tmp/agent-regia/<project>/...` directories (e.g. `prompts`, `reports`, `logs`, or `research/sandbox`, required for sandbox bind mounts). Tee each worker's line-buffered stdout/stderr (`stdbuf -oL -eL` where available) to `/tmp/agent-regia/<project>/logs/<task-id>.log` and print a `tail -f` command for live monitoring (prefer `zellij`: if `$ZELLIJ` is set and `zellij` is available, open a read-only background tab via `zellij action new-tab --no-focus --name "<task-id>" -- tail -f <log-path>`; otherwise, if `$TMUX` is set and `tmux` is available, open a read-only background window via `tmux new-window -d -n "<task-id>" "tail -f <log-path>"`, keeping the worker process itself under orchestrator timeout/exit-code control). Set `cwd` per `permission_mode` (see below) and pass a concise context slice (relevant files, interfaces, exact verification commands) so cheaper workers do not repeat exploration from scratch.
4. **Verify:** wait for completion (or abort on `timeout_sec`), read the canonical structured report, inspect `git status --short --untracked-files=all` and `git diff`, read any new untracked files directly (since `git diff` omits them), and run verification.
5. **Close & Learn:** close the task and update tracking. **Only if** a non-obvious, reusable surprise occurred (repeated failure, workaround, hidden constraint), deduplicate against existing entries and record 1-2 lines (`context -> rule/workaround`):
   - **Project quirk:** put the 1-2 line rule directly in `<target-repo>/AGENTS.md` (always read by agents). If a longer explanation or ADR is needed, store it in `<target-repo>/docs/` and add a 1-line link to it in `<target-repo>/AGENTS.md` so it is never buried.
   - **Worker/runner quirk:** update `best_for` or `limits` in `workers.local.yaml`.
   - Never duplicate task status here (that stays in the tracking workflow).

## Problem Analysis (Before Planning or Delegating)
- **Big picture first:** understand the real need and overall context before proposing a solution or creating issues.
- **Multiple perspectives:** for non-trivial design or architecture tasks, analyze the problem top-down and bottom-up, comparing at least 2 distinct options and trade-offs; add outside-in (how others solve it and common pitfalls) only for complex or unfamiliar tasks.
- **Critical and objective stance:** be direct and evidence-based, never sycophantic and never contrarian for sport. If a proposal, assumption, or constraint is flawed, ambiguous, or over-engineered (YAGNI/KISS), challenge it explicitly with the reason and concrete alternatives. When context is missing to judge properly, ask first before critiquing. For major architectural decisions or complex/high-risk plans, optionally dispatch a separate read-only devil's advocate worker (fresh context, no author bias) to try to break the plan and surface blind spots, failure modes, and over-engineering.
- **Clarify ambiguities first:** if requirements, constraints, or priorities are unclear, ask targeted questions before planning or dispatching. Batch all independent questions together in a single round, then ask a follow-up round only for dependent questions unlocked by those answers (avoid one-question-at-a-time turns).

## Worker Registry & Execution Contract
Before assigning any task, read the available worker registry:
1. `workers.local.yaml` (if present: actual machine configuration, gitignored).
2. Otherwise, `workers.example.yaml` (schema reference only; stop and ask the user to configure `workers.local.yaml` before dispatching real workers).

Each worker entry defines `command_template`, `timeout_sec`, and `permission_mode` so dispatch is deterministic and never hangs on interactive prompts:
- `sandbox_auto` *(default for normal logic/test/refactor tasks)*: auto-approve inside an OS sandbox (e.g. `bwrap` / Seatbelt / native CLI sandbox) or container with write access limited to the worktree + `/tmp/agent-regia/...`, `.git` read-only, and network disabled.
- `allowlist` / `supervised` *(exception for OS/GUI/hardware/dependency-install tasks)*: run without container isolation, usually with `max_parallel: 1`.
- `read_only_local` / `read_only_web`: read-only inspection (research and devil's advocate reviews); `read_only_web` enables network in an isolated empty temp `cwd` (see [domains/research/ORCHESTRATOR.md](domains/research/ORCHESTRATOR.md)).

Do not hardcode model names, endpoints, or quotas in prompts or issues. Always reference the `tier` and constraints defined in `workers.local.yaml`.

## General Routing Criteria
1. **Filter by compatible `permission_mode` first, then pick the cheapest suitable `tier`** (`free_local` -> `cheap` -> `medium` -> `strong`). Escalation never changes the task's access type (write, local read, or web); if no higher compatible worker exists, stop and ask the user.
2. **Respect `max_parallel`:** never launch more concurrent instances than configured for a worker (critical for local models with limited VRAM).
3. **Escalate on repeated failure:** if a worker fails twice (crash, timeout, failed verification, or scope violation) on the same task, move up one tier instead of retrying blindly. Attempt 2 must use a substantially different approach (for bugs: follow reproduce -> localize -> reduce -> fix -> guard). If `strong` fails twice (or `last_resort` fails), stop and ask the user.
4. **Last resort (`last_resort`):** manual opt-in 5th tier (never auto-escalated into); reserve for small, high-precision tasks or real blockers, never for long jobs or broad explorations.
5. **Working directory:** launch workers with `cwd` set to `<target-repo>` (or its assigned `git worktree`), **except** `read_only_web`, which must run in an empty temp `cwd` with secrets stripped. Always reference the relevant domain rules in `agent-regia` inside the prompt.

## Domain Index
Open **only** the orchestrator file for the relevant domain:

| Domain | Orchestrator playbook | Skills |
|---|---|---|
| **software** | [domains/software/ORCHESTRATOR.md](domains/software/ORCHESTRATOR.md) | `domains/software/skills/` |
| **research** | [domains/research/ORCHESTRATOR.md](domains/research/ORCHESTRATOR.md) | `domains/research/skills/` |
