# AGENTS.md - Shared Rules

Rules that apply to **every** agent operating under `agent-regia`, regardless of domain.

## Core Principles
- **Clarity and honesty:** when a requirement or constraint is genuinely ambiguous or blocking, state the doubt and ask for clarification instead of making unstated assumptions (domains may apply stricter rules where needed).
- **Strict scope:** execute only the assigned task; do not modify files or resources outside scope.
- **No fabrication:** never invent sources, facts, quotes, tool outputs, or unverified results. Clearly state what was verified and what was not.
- **Safety and integrity:** never read, overwrite, delete, or expose sensitive data, personal assets, or files outside the assigned task scope without explicit confirmation.
- **Concise output:** be concise and precise; omit unrequested preambles or discursive summaries (beyond any required structured report).

## Domain Index
Open **only** the domain relevant to the current task (avoid loading irrelevant rules into context):

| Domain | When to use | Worker rules | Orchestrator flow |
|---|---|---|---|
| **software** | Writing, fixing, refactoring, testing, and reviewing code | [domains/software/AGENTS.md](domains/software/AGENTS.md) | [domains/software/ORCHESTRATOR.md](domains/software/ORCHESTRATOR.md) |
| **research** | Read-only codebase spikes, technical investigations, and pre-project studies | [domains/research/AGENTS.md](domains/research/AGENTS.md) | [domains/research/ORCHESTRATOR.md](domains/research/ORCHESTRATOR.md) |

## Target Project Configuration
When operating on an external repository (target project), always read the `AGENTS.md` at the target project's root as well. Its specific rules stack on top of these and take precedence for local repository conventions.
