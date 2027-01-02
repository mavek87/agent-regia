# ORCHESTRATOR.md - Research Domain

Extends [../../ORCHESTRATOR.md](../../ORCHESTRATOR.md) for codebase spikes, technical comparisons, and pre-project studies.

## Research Loop (Max 1-2 Rounds)
1. **Frame:** define the concrete decision to unblock (never a vague "study X"), known constraints, and up to 3-5 blocking unknowns.
2. **Dispatch via `bin/dispatch`:**
   - **Default (lookup / small spike):** 1 worker in `--mode read_only_local` (with `--cwd <target-repo>`) or `--mode read_only_web` (worker must have `supports_web: true`).
   - **Major architectural decision:** up to 3 parallel orthogonal workers (e.g. `read_only_local` codebase constraints, `read_only_web` primary docs/benchmarks, and a `read_only_web` devil's advocate hunting strictly for failure modes and open issues).
   - Pass exact question, constraints, and `--report /tmp/agent-regia/<project>/research/<slug>.md`.
3. **Filter & Synthesize:** discard any factual claim missing a verifiable source or version/date; reconcile contradictions and weigh counter-evidence honestly.
4. **Gate:** if a blocking factual gap remains and round 1 just finished, run **one** narrow follow-up round (or propose a disposable POC task). Otherwise stop, present 2-3 options with trade-offs and a recommendation, and hand off approved decisions to `Plan & Approve`.

## Selective Persistence
- **Raw briefs:** stay ephemeral in `/tmp/agent-regia/<project>/research/<slug>.md`.
- **Durable syntheses:** promote only lasting decisions per `Close & Learn` in [../../ORCHESTRATOR.md](../../ORCHESTRATOR.md#orchestration-loop) (or into the user's external notes/Obsidian vault when passed as `<target-repo>`). Never store private notes inside `agent-regia`.
