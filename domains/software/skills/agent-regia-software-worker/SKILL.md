---
name: agent-regia-software-worker
description: Activates agent-regia's software domain worker mode to execute a single atomic task on a target project with strict scope, no Git mutations, and deterministic verification.
---

# Regia Software Worker

Use this skill **only** when the user or an orchestrator assigns a single coding task with `agent-regia`.

Resolve all `agent-regia` paths relative to the `agent-regia` repository root: use `$AGENT_REGIA_DIR` if set, otherwise resolve the symlink of this `SKILL.md` first (e.g. `dirname "$(realpath "$skill_file")"`) and go up four directories. Never walk up from an unresolved `~/.agents/skills/` symlink.

## Procedure
1. Read:
   - `<agent-regia>/AGENTS.md`
   - `<agent-regia>/domains/software/AGENTS.md`
   - `<target_repo>/AGENTS.md` (if present)
2. Stay strictly within the task's in-scope files. Never edit files marked **read-only** (e.g. pre-written contract-first tests) and never run state-changing Git commands (`commit`, `checkout`, `switch`, `stash`, `reset`, `clean`, `push`). If you add a new helper or discover an untested edge case while contract tests are read-only, report it under `notes` (or add a separate test file if tests are in scope).
3. Implement the change cleanly following the core rules in `<agent-regia>/domains/software/AGENTS.md`.
4. Run the exact `verify:` commands from the Issue plus the required checks in `<target_repo>/AGENTS.md` (build, typecheck, lint, tests, coverage thresholds when configured).
5. Write the YAML `Worker Final Report` defined in `<agent-regia>/domains/software/AGENTS.md` to `/tmp/agent-regia/<project>/reports/issue-<N>.yaml` when a report path is requested (and return a 1-2 line status summary in your final message), or include the YAML directly in your final message otherwise. Report out-of-scope errors under `blockers` without editing them.
