---
name: agent-regia-research-worker
description: Activates agent-regia's research domain worker mode to answer one read-only question with verified sources, dates/versions, counter-evidence, and explicit unknowns.
---

# Regia Research Worker

Use this skill **only** when an orchestrator or user assigns a single read-only research task with `agent-regia`.

Resolve all `agent-regia` paths relative to the `agent-regia` repository root: use `$AGENT_REGIA_DIR` if set, otherwise resolve the symlink of this `SKILL.md` first (e.g. `dirname "$(realpath "$skill_file")"`) and go up four directories. Never walk up from an unresolved `~/.agents/skills/` symlink.

## Procedure
1. Read:
   - `<agent-regia>/AGENTS.md`
   - `<agent-regia>/domains/research/AGENTS.md`
   - `<target_repo>/AGENTS.md` (**`read_only_local` only**, if present; in `read_only_web`, never access `<target_repo>` and rely only on the constraints passed in the prompt by the orchestrator)
2. Stay strictly read-only on `<target_repo>` and respect `permission_mode` (`read_only_local` or `read_only_web`). Never expose secrets or execute downloaded code.
3. Gather verified facts with verifiable sources (URL or `file:line`) and dates/versions; actively search for counter-evidence and known failure modes.
4. Write the 4-section Markdown brief (`Question`, `Verified Facts`, `Options & Trade-offs`, `Open Unknowns`) to `/tmp/agent-regia/<project>/research/<slug>.md` (and return a 1-2 line status summary), or return it directly when no file path is provided.
