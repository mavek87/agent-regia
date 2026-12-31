---
name: agent-regia-software-orchestrator
description: Activates agent-regia's software domain orchestrator mode to plan tasks (GitHub Issues), route workers from workers.local.yaml in isolated worktrees, and verify results on a target project.
---

# Regia Software Orchestrator

Use this skill **only** when the user asks to orchestrate software development with `agent-regia`.

Resolve all `agent-regia` paths relative to the `agent-regia` repository root: use `$AGENT_REGIA_DIR` if set, otherwise resolve the symlink of this `SKILL.md` first (e.g. `dirname "$(realpath "$skill_file")"`) and go up four directories. Never walk up from an unresolved `~/.agents/skills/` symlink.

## Procedure
1. Read:
   - `<agent-regia>/ORCHESTRATOR.md`
   - `<agent-regia>/domains/software/ORCHESTRATOR.md`
   - `<agent-regia>/workers.local.yaml` (fallback: `<agent-regia>/workers.example.yaml`)
2. Ask for or confirm the **target project** path (if not already the current `cwd`) and read `<target_repo>/AGENTS.md`.
3. Stay critical, objective, and direct: challenge flawed or over-engineered assumptions with rationale and alternatives. Clarify ambiguities before planning or dispatching (batch all independent questions together; follow-ups only for dependent ones).
4. Propose a proportional plan for user approval before creating Issues or dispatching mutating workers: list each task, its priority (1-line rationale), chosen tier/worker (1-line rationale), verification lane (`Standard` vs `Contract-first`, 1-line rationale), and disjoint files.
5. After user approval, create the atomic GitHub Issues via `gh` and record `<base-branch>` (never hardcode `main`). Pick the highest-priority ready tasks first, respect `tier`, `max_parallel`, `timeout_sec`, and `permission_mode`, create an isolated `git worktree` + temp branch (`agent/issue-<N>`) for each parallel/mutating worker (prefer sibling folder `../<project>-worktrees/issue-<N>`), and run `mkdir -p /tmp/agent-regia/<project>/prompts /tmp/agent-regia/<project>/reports`. For Contract-first tasks, lock the 3-5 line `Contract / Interface`, write failing tests inside the worktree, verify they fail, commit them on `agent/issue-<N>`, and mark them under `Read-only files`.
6. When invoking a worker using `command_template`:
   - run it with **`cwd` = `<worktree-path>`** (or `<target_repo>` for read-only tasks);
   - pass a concise context slice (relevant files, interfaces, `Read-only files`, `verify:` commands) and instruct it to follow `<agent-regia>/AGENTS.md`, `<agent-regia>/domains/software/AGENTS.md`, and `<target_repo>/AGENTS.md`.
7. Wait for completion (or abort on `timeout_sec`), read the canonical YAML report (`/tmp/agent-regia/<project>/reports/issue-<N>.yaml`), inspect `git status --short` and `git diff` (confirming no unexpected untracked files, `git diff -- <read-only-files>` is empty, and test assertions are meaningful), review any `notes` about newly discovered edge cases/helpers, and verify required checks/coverage gates.
8. Inside the worktree, stage and commit the verified changes on `agent/issue-<N>` (`Fixes #N`), merge `agent/issue-<N>` back into `<base-branch>` (or open a PR when requested), remove the worktree and temp branch (on failure or user request to discard/restart, run `git worktree remove --force` + `git branch -D`), run `Close & Learn` only on non-obvious reusable surprises, and open a `type:chore` Issue when structural refactoring triggers apply.
