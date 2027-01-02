# ORCHESTRATOR.md - Research Domain

Extends [../../ORCHESTRATOR.md](../../ORCHESTRATOR.md) for codebase spikes, technical investigations, and pre-project or cross-project studies.

## Permission Modes for Research
Research workers flip the software permission model (no code writes, optional web access):
- `read_only_local`: local codebase/docs inspection only, network disabled, `cwd = <target-repo>`.
- `read_only_web`: network enabled for official docs/issues/benchmarks. **Never** rely on prompt rules alone against prompt injection: launch with `cwd = /tmp/agent-regia/<project>/research/sandbox/` (an empty temp directory) and stripped secrets env vars (`~/.ssh`, `.env`, API tokens excluded) so external content has nothing to exfiltrate or execute.

## Research Loop (Anti-Loop Guarded)
1. **Frame:** state the concrete decision to unblock (never a vague "study X"), known facts, up to 3-5 blocking unknowns, and an explicit stop condition (**max 1-2 rounds**).
2. **Dispatch:**
   - **Default (simple lookup / small spike):** launch **1** focused read-only worker from `workers.local.yaml` (`read_only_local`, or a worker with `supports_web: true` in `read_only_web`).
   - **Major architectural decision only:** fan out up to **3** parallel orthogonal workers (e.g. one in `read_only_local` for codebase constraints, one in `read_only_web` for primary docs/benchmarks, and a dedicated **devil's advocate** in `read_only_web` looking strictly for failure modes, open issues, and reasons each option breaks).
   - Run `mkdir -p /tmp/agent-regia/<project>/prompts /tmp/agent-regia/<project>/logs /tmp/agent-regia/<project>/research/sandbox` before invoking `command_template`.
   - Pass each worker its exact question, constraints, `{cwd}` (`<target-repo>` for `read_only_local`; empty `sandbox/` dir for `read_only_web`), and output path `/tmp/agent-regia/<project>/research/<slug>.md`.
3. **Filter & Synthesize:**
   - Discard any factual claim missing a verifiable source or date/version.
   - Cross-check reports for contradictions and review counter-evidence honestly.
4. **Gate (max 1-2 rounds):**
   - **Blocking factual gap remains (and rounds < max):** run one narrow follow-up round targeting only that gap (or propose a disposable POC Issue).
   - **Facts are sufficient (or cap reached):** stop researching. Return 2-3 clear options, trade-offs, remaining unknowns, and a concrete recommendation to the user - then hand off approved decisions to `Plan & Approve` (e.g. in `domains/software/`).

## Research Routing by Tier
Pick from the same model entries in `../../workers.local.yaml` and launch them in read-only mode (`read_only_local`, or `read_only_web` only if `supports_web: true`):
- `free_local`: quick local file/pattern lookup (`read_only_local`) when context is small.
- `cheap`: focused codebase spike or single-topic doc lookup.
- `medium`: web doc/benchmark comparison or devil's advocate review (`read_only_web`).
- `strong`: synthesis, contradiction checking, and final decision brief.
- `last_resort`: never use for broad exploration or open-ended research.

## Where Outputs Live (Selective Persistence)
- **Raw worker briefs (ephemeral):** always stay in `/tmp/agent-regia/<project>/research/<slug>.md`. Dead ends and one-off lookups expire there without polluting any repo.
- **Durable syntheses (promoted only by the orchestrator when worth keeping):**
  - **Software project decision:** 1-2 line rule directly in `<target-repo>/AGENTS.md`; if longer context is warranted, save `<target-repo>/docs/research/YYYY-MM-DD-<slug>.md` (or `docs/adr/NNNN-<slug>.md`) and add a 1-line link in `<target-repo>/AGENTS.md`.
  - **Pre-project / cross-project study:** save into the user's external notes/Obsidian vault (passed as `<target-repo>`).
- Never store private study notes inside `agent-regia`.
