# agent-regia

Portable Markdown + YAML control room for multi-agent orchestration, tiered worker routing, and on-demand domain skills. Inspired by Karpathy's `AGENTS.md` approach, adapted for Git and GitHub Issues.

## Structure

```text
agent-regia/
├── AGENTS.md                       # Cross-domain worker rules, Domain Index, target AGENTS.md layering
├── ORCHESTRATOR.md                 # Cross-domain stance, loop, execution contract, routing, escalation
├── bin/
│   ├── run-worker                  # Deterministic worker runner (sandboxes, locks, timeouts, live logs)
│   └── verify-run                  # Deterministic post-run check (YAML report, scope, read-only files)
├── workers.example.yaml            # Generic worker registry template (committed)
├── workers.local.yaml              # Personal worker registry: models, commands, timeouts, limits (.gitignore)
├── .gitignore                      # Ignores workers.local.yaml, editor/temp files, .idea/, *.log
├── repomix.sh                      # Generates a repomix bundle excluding local/ignored files
├── README.md
└── domains/
    ├── software/
    │   ├── AGENTS.md               # Lean core rules for all workers, Git ban, Worker Final Report YAML
    │   ├── ORCHESTRATOR.md         # Architectural guidance, verification lanes, worktrees, DoD, refactors
    │   └── skills/
    │       └── agent-regia-software-orchestrator/SKILL.md
    └── research/
        ├── AGENTS.md               # Read-only rules, source/date traceability, counter-evidence, 4-section brief
        ├── ORCHESTRATOR.md         # Anti-loop research flow (1 default, up to 3 fan-out), selective persistence
        └── skills/
            └── agent-regia-research-orchestrator/SKILL.md
```

## How It Works

1. You talk **only** to the strong Orchestrator; it clarifies ambiguities in batched rounds and runs a short research loop when blocking facts are missing.
2. It presents a proportional `Plan & Approve` table (priority, tier, verification lane) before any worker runs.
3. After approval it executes deterministically through `bin/run-worker` (`--mode read|write`, optional `--web` and `--no-sandbox`) with `concurrency_group` `flock` locks, timeout enforcement, and live log tabs (Orca when running, else `zellij`/`tmux`).
4. It verifies each result with `git status`, `git diff`, and `verify:` checks, merges into `<base-branch>`, and records 1-2 line selective learnings.

## `run-worker` Flags & Sandbox Model

Two separate knobs control worker isolation:
- **Per-worker default (`sandbox` in `workers.local.yaml`):**
  - `bwrap` *(recommended on Linux)*: `bin/run-worker` wraps the worker in Bubblewrap (kernel-enforced read/write mounts, `.git` read-only, credentials and workspaces masked).
  - `native`: `bin/run-worker` passes `{sandbox_flag}` / `mode_flags` (default `--sandbox`) to the CLI's own built-in sandbox.
  - `none`: no OS filesystem sandbox (relies on prompt rules and `git worktree` diff review).
- **Per-task flags (`bin/run-worker`):**
  - `--mode write` *(default)*: read + edit `--cwd` only (`.git` read-only, no web).
  - `--mode read`: read-only on `--cwd` (writes only the report in `/tmp`, no web).
  - `--web`: web research in an empty `/tmp` folder with `<target-repo>` and user workspaces hidden (requires `--mode read` and `supports_web: true`).
  - `--no-sandbox`: disables the worker's sandbox for that single task (for installs/GUI/hardware; requires explicit user approval).

## Prerequisites & Setup

- **Prerequisites:** `git`, `gh` (for GitHub Issues), `realpath`, `python3` with `PyYAML`, plus optional `bwrap` (for `sandbox: bwrap` workers) and Orca / `zellij` / `tmux` (for live log tabs).
- **Setup:**
  1. Copy `workers.example.yaml` to `workers.local.yaml` and fill in your models, commands, timeouts, and limits.
  2. Symlink only the two orchestrator skills into `~/.agents/skills/`:

```bash
ln -s <agent-regia>/domains/software/skills/agent-regia-software-orchestrator ~/.agents/skills/agent-regia-software-orchestrator
ln -s <agent-regia>/domains/research/skills/agent-regia-research-orchestrator ~/.agents/skills/agent-regia-research-orchestrator
```

  3. Optionally export `AGENT_REGIA_DIR=<agent-regia>`.
- **Software session:** open your agent in `<target-repo>` and ask: *"Use `agent-regia-software-orchestrator` to plan and implement <feature/bug>."*
- **Research session:** open your agent in `<target-repo>` (or your notes vault) and ask: *"Use `agent-regia-research-orchestrator` to investigate <decision/question>."*
- **Target repo `AGENTS.md` checklist:**
  - Exact `build`, `typecheck`, `lint`, `test`, and coverage commands.
  - Language/framework conventions that differ from defaults (or config pointers).
  - 1-2 line durable project quirks or constraints learned over time.
  - Optional links to deeper docs in `docs/research/` or `docs/adr/`.

## Key Design Choices

- **Hub-and-spoke index:** root files hold cross-domain rules and Domain Index tables; domain specifics live under `domains/<name>/`.
- **Orchestrator-only global skills:** only the two orchestrator skills are exposed in `~/.agents/skills/`, keeping non-coding agents unpolluted.
- **Deterministic `bin/run-worker` runner:** sandboxes, `flock` concurrency groups, timeouts, and live logs are executable, not prose bash plumbing.
- **Proportional ceremony:** trivial edits stay lightweight, while parallel or high-risk work earns worktrees and GitHub Issues.
- **Two verification lanes + coverage gate:** explicit `verify:` commands for standard work, contract-first failing tests plus diff review for critical logic.
- **Ephemeral artifacts & selective persistence:** reports and research briefs land in `/tmp/agent-regia/`; only durable learnings go into `<target-repo>/AGENTS.md` or `docs/`.
- **Git worktree isolation:** mutating workers run in dedicated worktrees on temp branches; the orchestrator merges into `<base-branch>`.

## Repository Conventions

- **Language:** 100% English.
- **Portability:** zero hardcoded machine paths (use `<agent-regia>`, `<target-repo>`, or `~/`).
- **Punctuation:** ASCII `-` only (no Unicode en/em dashes).

## Adding a New Domain

Create `domains/<name>/` with `AGENTS.md` (quality principles, boundaries, minimum verification), `ORCHESTRATOR.md` (atomic work unit, routing to `workers.local.yaml`, Definition of Done), and its orchestrator skill, then add one row to the index tables in root `AGENTS.md` and `ORCHESTRATOR.md`. Create a new domain only when the unit of work and verification method genuinely change.
