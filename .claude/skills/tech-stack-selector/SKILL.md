---
name: tech-stack-selector
description: Reads a project spec, identifies required infrastructure components,
  asks the user for tech stack preferences per component, validates compatibility,
  scores the selection 0-10, and shows Claude's own recommendation for comparison.
  Invoked by /sdd-project Phase 1. Returns an approved tech stack record.
---

# Tech Stack Selection Protocol

## Phase 1 — Component Analysis

Read the spec passed by /sdd-project.

Identify which infrastructure categories the system requires.
Only include categories that are relevant to this spec.
Do NOT ask about components that are not needed.

Required categories (always ask):
- Language — the primary implementation language
- Framework — the web/API/CLI framework
- Testing framework — pre-fill from language choice, confirm

Conditional categories (ask ONLY if the spec needs them):
- Database — if spec needs any persistent storage
- ORM / query layer — if a database is selected
- Auth — if spec mentions users, login, sessions, tokens, or permissions
- Docker / infrastructure — always ask for project-level work
- Async / messaging — ONLY if spec has background jobs, queues, or events
- Observability (logging, metrics, tracing) — if spec has production/ops requirements

For each identified category, determine 3–4 concrete options.

Announce:
────────────────────────────────────────
TECH STACK SELECTION
Project: {project-name}

I identified these components from your spec:
  {list each required category and why it is needed}

I'll ask about each one in turn.
────────────────────────────────────────

## Phase 2 — Preference Elicitation

Ask about ONE category at a time. Do not batch questions.

Format for each question:

────────────────────────────────────────
{CATEGORY NAME IN CAPS}
{One sentence explaining why this component is needed for this spec.}

  A) {option} — {one-line trade-off}
  B) {option} — {one-line trade-off}
  C) {option} — {one-line trade-off}
  D) {option} — {one-line trade-off}
────────────────────────────────────────

Wait for the user's answer before asking the next category.

Example questions:

LANGUAGE
Your spec describes a backend API service. What language do you prefer?

  A) Python     — fast iteration, strong data/ML ecosystem, large hiring pool
  B) Go         — compiled, fast, excellent concurrency, strict typing
  C) TypeScript — full-stack consistency if frontend exists, large npm ecosystem
  D) Java       — enterprise ecosystem, strong tooling, verbose but predictable

DATABASE
Your spec needs persistent storage for user records and project data.

  A) PostgreSQL — relational, ACID, production-ready, handles concurrent writes
  B) MySQL      — relational, wide hosting support, slightly simpler ops
  C) SQLite     — zero-ops, file-based, single-writer only (no concurrent workers)
  D) MongoDB    — document store, flexible schema, good for unstructured data

AUTH
Your spec mentions user accounts and protected routes.

  A) JWT (stateless)        — no server-side session storage, scales horizontally
  B) Session-based          — server-stored sessions, easier revocation
  C) API keys               — good for machine-to-machine, simple to implement
  D) OAuth2 / third-party   — Auth0, Clerk — fast to ship, no auth code to maintain

DOCKER
Will this project be containerised?

  A) Yes — Docker Compose for local dev + production
  B) Yes — Docker only for local dev, bare metal / PaaS for production
  C) No  — deploy directly to PaaS (fly.io, Railway, Heroku, etc.)
  D) No  — self-hosted VM, no containers

## Phase 3 — Validation and Scoring

After all choices are collected, run a compatibility check.

Compatibility rules (flag these):
- SQLite + multiple worker processes → ISSUE: SQLite cannot handle concurrent writes
- SQLite + production cloud deploy (multi-instance) → WARN: not suitable
- Django + ASGI async views mixed with sync ORM calls → WARN: sync/async pattern risk
- JWT + session-based auth both selected → ISSUE: pick one auth strategy
- No Docker + Kubernetes → ISSUE: K8s requires containers

Score each choice 0–10:
- 10: industry standard for this use case, excellent tooling, proven at scale
- 7–9: good choice, minor trade-offs
- 4–6: workable, notable trade-offs worth stating
- 0–3: significant mismatch or known compatibility issue

Claude's recommendation: independently determine the optimal stack for this spec
based on use case, production-readiness, and ecosystem maturity.

Present results:

────────────────────────────────────────
YOUR STACK                          CLAUDE'S RECOMMENDATION
─────────────────────────────────── ────────────────────────────────────
Language:    {choice}          ✓    {rec}                         N/10
Framework:   {choice}               {rec}  ← {reason}             N/10
Database:    {choice}               {rec}  ← {reason}             N/10
Auth:        {choice}          ✓    {rec}                         N/10
Docker:      {choice}          ✓    {rec}                         N/10
Testing:     {choice}          ✓    {rec}                         N/10

Overall: N.N / 10

{List any ISSUE or WARN items with one-line explanations.}
{List specific recommendations only if score < 7 for any item.}

A) Approve my stack as-is
B) Switch to Claude's full recommendation
C) Swap individual choices
────────────────────────────────────────

★ GATE: Wait for user approval. If C selected, ask which choices to swap and
re-run validation after each change. Do not return until user selects A or B.

## Phase 4 — Return

Return the approved tech stack as a structured record:

```
APPROVED TECH STACK
Language:       {language}
Framework:      {framework}
Database:       {database or "none"}
ORM:            {orm or "none"}
Auth:           {auth approach or "none"}
Docker:         {yes/no + details}
Async/queue:    {technology or "none"}
Logging:        {approach}
Test framework: {framework}
Linter:         {linter}
```

Pass this record back to /sdd-project for use in Phase 2 (architecture.md generation).
