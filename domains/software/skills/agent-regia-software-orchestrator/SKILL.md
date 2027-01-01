---
name: agent-regia-software-orchestrator
description: Activates agent-regia's software domain orchestrator mode to plan tasks (GitHub Issues), route workers from workers.local.yaml in isolated worktrees, and verify results on a target project.
---

# Regia Software Orchestrator

Use this skill **only** when the user asks to orchestrate software development with `agent-regia`.

Resolve all `agent-regia` paths relative to the `agent-regia` repository root: use `$AGENT_REGIA_DIR` if set, otherwise resolve the symlink of this `SKILL.md` first (e.g. `dirname "$(realpath "$skill_file")"`) and go up four directories. Never walk up from an unresolved `~/.agents/skills/` symlink.

## Procedure
1. Read (single source of truth for all rules, worktrees, verification, and closing flow):
   - `<agent-regia>/ORCHESTRATOR.md`
   - `<agent-regia>/domains/software/ORCHESTRATOR.md`
   - `<agent-regia>/domains/software/github-workflow.md`
   - `<agent-regia>/workers.local.yaml` (if missing, read `<agent-regia>/workers.example.yaml` as schema reference only and ask the user to configure `workers.local.yaml` before dispatching real workers)
2. Confirm the **target project** path (if not already the current `cwd`) and read `<target_repo>/AGENTS.md`.
3. Follow the orchestration loop defined in those documents strictly (do not duplicate or override rules from memory). When dispatching a worker, include a concise context slice and instruct it to follow `<agent-regia>/AGENTS.md`, `<agent-regia>/domains/software/AGENTS.md`, and `<target_repo>/AGENTS.md`.
