---
name: agent-regia-research-orchestrator
description: Activates agent-regia's research domain orchestrator mode to run read-only codebase spikes or web investigations with source verification, counter-evidence, and anti-loop caps.
---

# Regia Research Orchestrator

Use this skill **only** when the user asks to investigate options, run technical spikes, or study a topic with `agent-regia` (standalone or to unblock planning in `domains/software/`).

Resolve all `agent-regia` paths relative to the `agent-regia` repository root: use `$AGENT_REGIA_DIR` if set, otherwise resolve the symlink of this `SKILL.md` first (e.g. `dirname "$(realpath "$skill_file")"`) and go up four directories. Never walk up from an unresolved `~/.agents/skills/` symlink.

## Procedure
1. Read:
   - `<agent-regia>/ORCHESTRATOR.md`
   - `<agent-regia>/domains/research/ORCHESTRATOR.md`
   - `<agent-regia>/workers.local.yaml` (fallback: `<agent-regia>/workers.example.yaml`)
2. Confirm `<target-repo>` (codebase or external Obsidian/notes vault, or none for standalone research) and read `<target-repo>/AGENTS.md` if present.
3. Frame the exact decision to unblock, known facts, blocking unknowns, and stop condition (max 1-2 rounds).
4. Run `mkdir -p /tmp/agent-regia/<project>/prompts /tmp/agent-regia/<project>/research/sandbox` and dispatch dedicated profiles from `workers.local.yaml`:
   - **1** focused worker (`research-local` with `cwd = <target-repo>`, or `research-web` with `cwd = /tmp/agent-regia/<project>/research/sandbox/` and stripped secrets env) for simple lookups;
   - up to **3** parallel orthogonal workers (including a devil's advocate) only for major architectural decisions.
5. Read the returned Markdown briefs, discard any claim without verifiable source and date/version, and check contradictions/counter-evidence.
6. After at most 1-2 rounds, stop and present options, trade-offs, open unknowns, and a recommendation to the user (or feed directly into `Plan & Approve`).
7. Promote durable syntheses only when warranted: 1-2 lines in `<target-repo>/AGENTS.md` (with optional link to `docs/research/` or `docs/adr/`), or into the external vault for cross-project/pre-project studies.
