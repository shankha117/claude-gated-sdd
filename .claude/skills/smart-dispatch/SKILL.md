---
name: smart-dispatch
description: Reads the approved plan and decides whether to use subagents or 
  sequential execution. Produces a dispatch table showing agent count (1-3), 
  task assignments, file ownership, and execution order. Invoked automatically 
  by /sdd after plan approval.
---

# Smart Dispatch Protocol

## Phase 1 — Load Plan
Read the approved plan from docs/superpowers/{feature-name}/plans/
  (most recently written plan file).
Read docs/session/risk-map.md for high-risk areas.

## Phase 2 — Dependency Analysis
For each task in the plan:
  - List the files it reads and writes
  - Identify if it depends on output from another task
  - Mark as INDEPENDENT if it has no shared file writes with other tasks
  - Mark as DEPENDENT if it reads files written by another task

## Phase 3 — Dispatch Decision
Apply these rules in order:

RULE 1 — If all tasks are DEPENDENT (sequential chain):
  → Use 1 agent, sequential execution.
  → Reason: subagents add coordination overhead with no parallelism benefit.

RULE 2 — If 2+ task groups are fully INDEPENDENT:
  → Use subagents, maximum 3.
  → Each subagent owns one independent group.
  → Reason: parallel execution with zero conflict risk.

RULE 3 — If mixed (some independent, some dependent):
  → Use subagents for the independent group.
  → Run dependent tasks sequentially after independent ones complete.
  → Maximum 3 subagents total.

RULE 4 — If any task touches a HIGH RISK file from risk-map.md:
  → That task runs last, regardless of dependency order.
  → Reason: high-risk changes after safe scaffolding is in place.

## Phase 4 — Produce Dispatch Table
Write docs/session/dispatch-table.md:

```markdown
# Dispatch Table
Generated: [timestamp]
Mode: [Subagents / Sequential / Mixed]
Agent count: [1 / 2 / 3]

## Execution Plan

### Agent 1 [or: Sequential Step 1]
Tasks: [task numbers from plan]
Files owned: [exact file paths]
Depends on: [nothing / Agent 2 completing first]
Runs: [first / after Agent X]

### Agent 2 (if applicable)
Tasks: [task numbers from plan]
Files owned: [exact file paths]
Depends on: [nothing / Agent 1 completing first]
Runs: [in parallel with Agent 1 / after Agent 1]

## Conflict Check
Shared files: [none / list any files touched by multiple agents — should be zero]

## Risk-Ordered Changes
These high-risk files are scheduled last:
- [file]: [which agent, which task]
```

## Phase 5 — Present and Gate
Show the dispatch table to the user.
Explain the dispatch decision in 2 sentences: why this mode, why this order.
End with:

────────────────────────────────────────
DISPATCH TABLE READY

Agent count: [N]
Mode: [Subagents / Sequential / Mixed]

[paste the table summary here]

  A) Approve — begin implementation
  B) Change to sequential (1 agent, simpler)
  C) Change to subagents (parallel, faster)
  D) Edit task assignment

────────────────────────────────────────

Do not begin implementation until the user selects A.
