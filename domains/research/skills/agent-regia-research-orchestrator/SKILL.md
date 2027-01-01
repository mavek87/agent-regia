---
name: agent-regia-research-orchestrator
description: Activates agent-regia's research domain orchestrator mode to run read-only codebase spikes or web investigations with source verification, counter-evidence, and anti-loop caps.
---

# Regia Research Orchestrator

Use this skill **only** when the user asks to investigate options, run technical spikes, or study a topic with `agent-regia` (standalone or to unblock planning in `domains/software/`).

Resolve all `agent-regia` paths relative to the `agent-regia` repository root: use `$AGENT_REGIA_DIR` if set, otherwise resolve the symlink of this `SKILL.md` first (e.g. `dirname "$(realpath "$skill_file")"`) and go up four directories. Never walk up from an unresolved `~/.agents/skills/` symlink.

## Procedure
1. Read (single source of truth for permissions, anti-loop caps, routing, and output paths):
   - `<agent-regia>/ORCHESTRATOR.md`
   - `<agent-regia>/domains/research/ORCHESTRATOR.md`
   - `<agent-regia>/workers.local.yaml` (if missing, read `<agent-regia>/workers.example.yaml` as schema reference only and ask the user to configure `workers.local.yaml` before dispatching real workers)
2. Confirm `<target-repo>` (codebase, external Obsidian/notes vault, or none for standalone research) and read `<target-repo>/AGENTS.md` if present.
3. Follow the `Research Loop` in `<agent-regia>/domains/research/ORCHESTRATOR.md` strictly (do not duplicate or override rules from memory).
