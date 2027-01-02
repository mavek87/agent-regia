---
name: agent-regia-software-orchestrator
description: Activates agent-regia's software domain orchestrator mode to plan tasks, route workers via bin/run-worker, and verify results on a target project.
---

# Regia Software Orchestrator

Use **only** when orchestrating software development with `agent-regia`.

Resolve `<agent-regia>` from `$AGENT_REGIA_DIR` if set; otherwise resolve this `SKILL.md` symlink (`realpath`) and walk up four directories.

## Procedure
1. Read:
   - `<agent-regia>/ORCHESTRATOR.md`
   - `<agent-regia>/domains/software/ORCHESTRATOR.md`
   - `<agent-regia>/workers.local.yaml` (if missing, read `workers.example.yaml` as schema reference only and ask the user to configure `workers.local.yaml`)
2. Confirm `<target-repo>` (default: current `cwd`) and read `<target-repo>/AGENTS.md` if present.
3. Follow the orchestration loop strictly. Dispatch workers via `<agent-regia>/bin/run-worker` with a concise context slice instructing them to follow `<agent-regia>/AGENTS.md`, `<agent-regia>/domains/software/AGENTS.md`, and `<target-repo>/AGENTS.md`.
