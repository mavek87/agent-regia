---
name: agent-regia-research-orchestrator
description: Activates agent-regia's research domain orchestrator mode to run read-only codebase spikes or web investigations via bin/dispatch with source verification and anti-loop caps.
---

# Regia Research Orchestrator

Use **only** when investigating options, running technical spikes, or studying a topic with `agent-regia`.

Resolve `<agent-regia>` from `$AGENT_REGIA_DIR` if set; otherwise resolve this `SKILL.md` symlink (`realpath`) and walk up four directories.

## Procedure
1. Read:
   - `<agent-regia>/ORCHESTRATOR.md`
   - `<agent-regia>/domains/research/ORCHESTRATOR.md`
   - `<agent-regia>/workers.local.yaml` (if missing, read `workers.example.yaml` as schema reference only and ask the user to configure `workers.local.yaml`)
2. Confirm `<target-repo>` (codebase, external notes/Obsidian vault, or none for standalone web research) and read `<target-repo>/AGENTS.md` if present.
3. Follow the `Research Loop` strictly and launch read-only workers via `<agent-regia>/bin/dispatch`.
