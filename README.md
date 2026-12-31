# agent-regia

Portable Markdown + YAML control room for multi-agent orchestration, tiered worker routing, and on-demand domain skills. Inspired by Karpathy's `AGENTS.md` / LLM wiki approach, adapted to work with Git and GitHub Issues instead of duplicated per-repo agent boilerplate or `STATE.md` files.

## Structure

```text
agent-regia/
├── AGENTS.md                       # Cross-domain worker rules, Domain Index, target AGENTS.md layering
├── ORCHESTRATOR.md                 # Cross-domain stance, loop, execution contract, routing, escalation
├── workers.example.yaml            # Generic worker registry template (committed)
├── workers.local.yaml              # Personal worker registry: models, commands, timeouts, limits (.gitignore)
├── .gitignore                      # Ignores workers.local.yaml, editor/temp files, .idea/, *.log
├── repomix.sh                      # Generates a repomix bundle excluding local/ignored files
├── README.md
└── domains/
    ├── software/
    │   ├── AGENTS.md               # Lean core rules for all workers, Git ban, Worker Final Report YAML
    │   ├── ORCHESTRATOR.md         # Architectural guidance, verification lanes, worktrees, DoD, refactors
    │   ├── github-workflow.md      # Issue format, labels, decomposition, closing flow
    │   └── skills/
    │       ├── agent-regia-software-orchestrator/SKILL.md
    │       └── agent-regia-software-worker/SKILL.md
    └── research/
        ├── AGENTS.md               # Read-only rules, source/date traceability, counter-evidence, 4-section brief
        ├── ORCHESTRATOR.md         # Anti-loop research flow (1 default, up to 3 fan-out), selective persistence
        └── skills/
            ├── agent-regia-research-orchestrator/SKILL.md
            └── agent-regia-research-worker/SKILL.md
```

## How It Works

1. You talk **only** to the Orchestrator (strong tier).
2. It clarifies ambiguities in batched rounds (and runs a short read-only cycle in `domains/research/` if blocking facts are missing).
3. It presents a proportional `Plan & Approve` summary with priority, tier, and verification lane rationales.
4. Only after your approval does it open GitHub Issues, dispatch isolated workers (`git worktree` + sandbox for code, read-only for research), verify report + `git status --short` + `git diff` + checks, commit/merge back into `<base-branch>`, and clean up the worktrees.

## Prerequisites & Quick Examples

- **Prerequisites:** `git`, `gh` authenticated (for `domains/software/`), `realpath`, and your runner CLIs/wrappers configured in `workers.local.yaml`.
- **Software session:** open your agent in `<target-repo>` and ask: *"Use `agent-regia-software-orchestrator` to plan and implement <feature/bug>."*
- **Research session:** open your agent in `<target-repo>` (or your Obsidian vault / standalone folder) and ask: *"Use `agent-regia-research-orchestrator` to investigate <decision/question>."*

## Target Repo `AGENTS.md` Checklist

When hooking up a new project, keep a lean `<target-repo>/AGENTS.md` containing:
- Exact `build`, `typecheck`, `lint`, `test`, and coverage-threshold commands.
- Language/framework-specific conventions that differ from defaults (or lint/formatter config pointers).
- Short 1-2 line durable project quirks or constraints learned over time.
- Optional 1-line links to deeper docs in `docs/research/` or `docs/adr/` so they are not buried.

## Setup and Usage with a Target Project

1. Copy `workers.example.yaml` to `workers.local.yaml` (gitignored) and fill in your real models, `command_template`, `timeout_sec`, `permission_mode`, costs, and limits.
2. Expose the on-demand skills via symlink into `~/.agents/skills/` (do not symlink into global CLI config files such as `~/.gemini/GEMINI.md`):

```bash
ln -s <agent-regia>/domains/software/skills/agent-regia-software-orchestrator ~/.agents/skills/agent-regia-software-orchestrator
ln -s <agent-regia>/domains/software/skills/agent-regia-software-worker ~/.agents/skills/agent-regia-software-worker
ln -s <agent-regia>/domains/research/skills/agent-regia-research-orchestrator ~/.agents/skills/agent-regia-research-orchestrator
ln -s <agent-regia>/domains/research/skills/agent-regia-research-worker ~/.agents/skills/agent-regia-research-worker
```

Optionally export `AGENT_REGIA_DIR=<agent-regia>` (otherwise skills resolve their symlink with `realpath` before walking up four directories).

3. When running a structured workflow on `<target-repo>`, activate the domain skill or instruct the agent to follow `ORCHESTRATOR.md` with the target repository path.
4. Run workers inside `<target-repo>` or their assigned `git worktree` (always isolated for parallel/mutating tasks) so models avoid path errors and discover `<target-repo>/AGENTS.md` automatically.

## Key Design Decisions

- **Hub-and-spoke / index pattern:** Root [AGENTS.md](AGENTS.md) and [ORCHESTRATOR.md](ORCHESTRATOR.md) hold only genuinely cross-domain rules plus Domain Index tables. Domain-specific rules live under `domains/<name>/`.
- **On-demand skills instead of global config symlinks:** Symlinking into global files like `~/.gemini/GEMINI.md` pollutes non-coding agents (research, transcription, etc.). Skills are exposed on demand in `~/.agents/skills/` with unique `agent-regia-<domain>-*` names.
- **No `knowledge/` folder for now (YAGNI):** Project-specific knowledge stays in `<target-repo>/docs/`; local quirks stay in gitignored configs or local skills.
- **Critical, objective orchestrator:** [ORCHESTRATOR.md](ORCHESTRATOR.md) explicitly avoids sycophancy: challenges flawed or over-engineered ideas with rationale and alternatives, asks batched independent questions first, presents a proportional plan (with 1-line rationales for priority and tier) for user approval before acting, and runs `Intake & Analyze -> Plan & Approve -> Track & Dispatch -> Verify -> Close & Learn` without a separate `lessons.md` (durable 1-2 line quirks go directly in `<target-repo>/AGENTS.md`; longer docs in `docs/` linked from `AGENTS.md`).
- **Executable dispatch contract and permission modes:** `workers.example.yaml` defines `command_template`, `timeout_sec`, and `permission_mode` (`sandbox_auto`, `allowlist` / `supervised` for coding; `read_only_local` / `read_only_web` for research).
- **Research domain (`domains/research/`):** Read-only codebase spikes, web investigations, and pre-project studies with source/date traceability, mandatory counter-evidence (and optional devil's advocate worker on major architectural decisions), and a 1-2 round anti-loop cap. Raw briefs stay ephemeral in `/tmp/agent-regia/<project>/research/<slug>.md`; only durable syntheses are promoted to `<target-repo>/AGENTS.md` / `docs/research/` (or an external notes/Obsidian vault passed as `<target-repo>`).
- **Git worktree isolation and base-branch merge:** Parallel/mutating workers run in dedicated `git worktree` + temp branches (`agent/issue-<N>`) branched from the recorded `<base-branch>` (never hardcoded `main`). Workers are banned from state-changing Git commands; the orchestrator verifies and merges back into `<base-branch>` (PRs optional for high-risk or team workflows).
- **Lean worker rules + orchestrator architectural guidance:** [domains/software/AGENTS.md](domains/software/AGENTS.md) keeps ~8 enforceable core rules for all workers so small local models stay focused. Architectural principles (SOLID, DDD, Design Patterns, layer/DTO separation) live in [domains/software/ORCHESTRATOR.md](domains/software/ORCHESTRATOR.md) and are translated into concrete Issue files and interfaces.
- **Two verification lanes + coverage gate:** Standard lane uses explicit exit-code-0 `verify:` commands (build/typecheck/lint/smoke). Contract-first lane (bugs, non-trivial pure logic, critical invariants) locks a 3-5 line `Contract / Interface`, writes failing tests first, marks them `Read-only files`, and verifies they stay untouched in `git diff`. High coverage is enforced by target-repo automated thresholds plus orchestrator diff review.
- **GitHub Issues only (no Kanban overhead):** See [domains/software/github-workflow.md](domains/software/github-workflow.md) for Issue format, minimal labels (`type:*`, optional `priority:high`, `source:customer`/`source:internal`, `area:*`, `tier:*`), Parent + Sub-issue decomposition, and Closing Flow.
- **Refactoring triggers:** Micro-refactoring stays in scope; structural refactoring is tracked as a dedicated `type:chore` Issue triggered by worker report `notes`, >3 files / unrelated breakage, or end-of-milestone reviews.
- **Canonical structured handoff:** When a report path is requested, workers write YAML (`issue`, `status`, `files_changed`, `checks`, `summary`, `blockers`, `notes`) to `/tmp/agent-regia/<project>/reports/issue-<N>.yaml` and return only a 1-2 line status summary.
- **Optional `/goal` loops:** Used only when `supports_goal_loop: true` and acceptance criteria are automatically verifiable, with explicit stop conditions (green + clean diff, or blocked after 2 attempts -> escalate one tier).

## Repository Conventions

- **Language:** 100% English across the repository.
- **Portability:** Zero hardcoded machine paths (use `<agent-regia>`, `<target-repo>`, or `~/`).
- **Punctuation:** ASCII `-` only (no Unicode en/em dashes).

## Adding a New Domain

Create `domains/<name>/` with `AGENTS.md` (quality principles, boundaries, minimum verification) and `ORCHESTRATOR.md` (atomic work unit, routing to `workers.local.yaml`, Definition of Done), then add one row to the index tables in [AGENTS.md](AGENTS.md) and [ORCHESTRATOR.md](ORCHESTRATOR.md). Create a new domain only when the unit of work and verification method genuinely change.
