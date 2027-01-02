# AGENTS.md - Shared Worker & Agent Rules

Universal rules for every agent operating under `agent-regia`.

## Core Principles
- **Clarity:** when a blocking requirement is ambiguous, state the doubt and ask instead of guessing.
- **Strict scope:** execute only the assigned task; never touch files or resources outside scope.
- **No fabrication:** never invent sources, APIs, tool outputs, or unverified results. State clearly what was verified.
- **Safety:** never read, expose, overwrite, or delete secrets, credentials, or personal files outside task scope.
- **Concise output:** omit preambles and filler; return structured facts or the requested report format.

## Target Project Layering
Always read `<target-repo>/AGENTS.md` when present (except in isolated `read_only_web` tasks). Target repository conventions take precedence locally.

## Worker Domain Index
Open **only** the worker rules for your assigned domain:

| Domain | When to use | Worker rules |
|---|---|---|
| **software** | Writing, fixing, refactoring, and testing code | [domains/software/AGENTS.md](domains/software/AGENTS.md) |
| **research** | Read-only codebase spikes and technical/web investigations | [domains/research/AGENTS.md](domains/research/AGENTS.md) |
