---
name: epic-planner
description: Takes a high-level project goal and breaks it into epics, then breaks 
  each epic into ordered stories. Writes structured story files into 
  docs/superpowers/epics/. Produces a dependency graph showing build order. 
  Invoked by /new-project after project-init completes.
---

# Epic Planner Protocol

## Phase 1 — Load Context
Read .claude/architecture.md for the project structure and stack.
Read the project goal passed by the /new-project command.

## Phase 2 — Epic Decomposition
Break the project goal into 2-5 epics.
Each epic is a coherent, independently shippable capability.

Rules for epic decomposition:
  - Each epic must be valuable on its own if nothing else is built.
  - Epics should have minimal dependencies on each other.
  - An epic that everything else depends on goes first.
  - An epic should take roughly 3-7 stories to complete.

Present epics to the user as:

────────────────────────────────────────
EPIC DECOMPOSITION

Epic 1: {epic-name}
  Goal: [one sentence]
  Value: [why this is independently valuable]
  Depends on: [none / Epic N]

Epic 2: {epic-name}
  Goal: [one sentence]
  Value: [why this is independently valuable]
  Depends on: [none / Epic N]

[etc.]

Build order: Epic 1 → Epic 3 → Epic 2
Reason: [why this order]

  A) Approve this epic breakdown
  B) Edit epic [N]
  C) Add a missing epic
  D) Merge two epics
────────────────────────────────────────

★ GATE: Wait for user approval before proceeding.

## Phase 3 — Story Decomposition
For each approved epic, break it into 3-7 stories.
Each story is a single /sdd run — one focused piece of work.

Rules for story decomposition:
  - A story must be completable in one SDD session.
  - Stories within an epic must have a clear build order.
  - Each story produces working, tested code — no half-built states.
  - Name stories with a number prefix for ordering: 01-setup-models, 02-add-routes

Present each epic's stories one at a time:

────────────────────────────────────────
EPIC 1: {epic-name} — Story Breakdown

Story 01: {story-name}
  What to build: [one sentence]
  Acceptance criteria:
    - [ ] [criterion]
    - [ ] [criterion]
  Depends on: [none / Story N]

Story 02: {story-name}
  What to build: [one sentence]
  Acceptance criteria:
    - [ ] [criterion]
    - [ ] [criterion]
  Depends on: Story 01

[etc.]

  A) Approve stories for this epic
  B) Edit story [N]
  C) Split story [N] — too large
  D) Merge stories [N] and [M] — too small
────────────────────────────────────────

★ GATE: Wait for approval of each epic's stories before moving to the next epic.

## Phase 4 — Write Epic Artifacts
For each approved epic, create:

docs/superpowers/epics/{epic-name}/epic-brief.md:
```markdown
# Epic: {epic-name}
Created: [YYYY-MM-DD]
Goal: [one sentence]
Value: [why independently valuable]
Status: not started

## Stories
| # | Story | Status | Depends On |
|---|-------|--------|------------|
| 01 | {story-name} | not started | — |
| 02 | {story-name} | not started | Story 01 |
[etc.]

## Key Decisions
[to be filled as stories complete]

## Open Questions
[to be filled as stories complete]
```

docs/superpowers/epics/{epic-name}/dependency-graph.md:
```markdown
# Dependency Graph: {epic-name}
Generated: [YYYY-MM-DD]

## Story Dependencies
Story 01 → Story 02 → Story 04
Story 01 → Story 03 → Story 04
Story 04 → Story 05

## Build Order
[ordered list — safest sequence to build in]

## Parallel Opportunities
Stories [N] and [M] have no dependencies between them 
and can be built in either order.
```

For each story, create:
docs/superpowers/epics/{epic-name}/stories/{story-name}/story-brief.md:
```markdown
# Story: {story-name}
Epic: {epic-name}
Order: [N of total]
Status: not started
Created: [YYYY-MM-DD]

## What to Build
[one clear paragraph]

## Acceptance Criteria
- [ ] [criterion]
- [ ] [criterion]

## Depends On
[none / story names]

## Feeds Into
[none / story names that need this story complete first]

## Notes
[anything the implementer should know going in]
```

## Phase 5 — Produce Build Queue
After all epics and stories are written, produce a prioritized build queue:

────────────────────────────────────────
BUILD QUEUE

Ready to build now (no unmet dependencies):
  1. /sdd Epic 1 — Story 01: {story-name}
  2. /sdd Epic 2 — Story 01: {story-name}  [if no epic dependencies]

Blocked until above complete:
  3. /sdd Epic 1 — Story 02: {story-name}
  [etc.]

To start building, run:
  /sdd {story description}
  The pipeline will detect EPIC MODE automatically.
────────────────────────────────────────

Return the build queue to the /new-project command.
