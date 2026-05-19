---
name: story-planner
description: Takes a project spec and architecture.md, breaks the project into
  3–15 ordered stories, gets user approval, then writes project-brief.md,
  dependency-graph.md, and a story-brief.md per story under
  docs/superpowers/project/. Returns a build queue to /sdd-project.
  Invoked by /sdd-project Phase 3.
---

# Story Planner Protocol

## Phase 1 — Load Context

Read the spec content passed by /sdd-project.
Read `.claude/architecture.md` for the approved tech stack and component structure.

## Phase 2 — Story Decomposition

Break the project into 3–15 stories.

Rules:
- Each story must be completable in one SDD session (one focused piece of work)
- Each story produces working, tested code — no half-built states left behind
- Name stories with a zero-padded number prefix: `01-setup-models`, `02-add-routes`
- The story that everything else depends on goes first (foundation story)
- Foundation story typically: project scaffold, data models, core configuration
- 3–7 stories for small/medium projects; up to 15 for large systems
- Stories within a dependency chain must be strictly ordered
- Independent stories (no dependency between them) can be noted as parallelisable

Present to user:

────────────────────────────────────────
STORY BREAKDOWN: {project-name}

Story 01: {story-name}
  What to build: [one sentence]
  Acceptance criteria:
    - [ ] [specific, testable criterion]
    - [ ] [specific, testable criterion]
  Depends on: none

Story 02: {story-name}
  What to build: [one sentence]
  Acceptance criteria:
    - [ ] [specific, testable criterion]
  Depends on: Story 01

[etc. — show ALL stories before asking for approval]

Build order: 01 → 02 → 04, 01 → 03 → 04
Parallel: Stories 02 and 03 have no dependency — can be built in either order.

  A) Approve this breakdown
  B) Edit story [N] — describe what to change
  C) Split story [N] — too large for one SDD session
  D) Merge stories [N] and [M] — too small, should be one story
────────────────────────────────────────

★ GATE: Wait for user approval before writing any files.
If B, C, or D: apply the change, re-present the full updated list, and wait again.

## Phase 3 — Write Project Artifacts

After approval, write all files.

### project-brief.md

Write `docs/superpowers/project/project-brief.md`:

```markdown
# Project: {project-name}
Created: {YYYY-MM-DD}
Source spec: {file path or "inline description"}
Status: in progress

## Stories
| # | Story | Status | Depends On |
|---|-------|--------|------------|
| 01 | {story-name} | not started | — |
| 02 | {story-name} | not started | Story 01 |
[one row per story]

## Key Decisions
[filled as stories complete — do not pre-fill]

## Open Questions
[filled as stories complete — do not pre-fill]
```

### dependency-graph.md

Write `docs/superpowers/project/dependency-graph.md`:

```markdown
# Dependency Graph: {project-name}
Generated: {YYYY-MM-DD}

## Story Dependencies
[Show chains, e.g.:]
01 → 02 → 04
01 → 03 → 04

## Parallel Opportunities
[List pairs/groups with no dependency between them, or "none".]

## Build Queue

Ready now (no unmet dependencies):
  1. Story 01: {story-name}

Blocked until Story 01 is complete:
  2. Story 02: {story-name}
  3. Story 03: {story-name}

[Continue for all stories in safe build order.]
```

### story-brief.md (one per story)

Write `docs/superpowers/project/stories/{story-name}/story-brief.md` for each story:

```markdown
# Story: {story-name}
Project: {project-name}
Order: {N} of {M}
Status: not started
Created: {YYYY-MM-DD}

## What to Build
[One clear paragraph — enough for an implementer with no other context.]

## Acceptance Criteria
- [ ] {specific, testable criterion}
- [ ] {specific, testable criterion}

## Depends On
[none / list story names that must be complete before this one starts]

## Feeds Into
[none / list story names that require this story to be complete first]

## Notes
[Anything the implementer should know: constraints from the spec, patterns
to follow from architecture.md, known sharp edges. Leave blank if none.]
```

## Phase 4 — Return Build Queue

After all files are written, confirm:

```bash
ls docs/superpowers/project/
ls docs/superpowers/project/stories/
```

Return the ordered build queue to /sdd-project:

```
BUILD QUEUE
Ready now:
  Story 01: {story-name}

Blocked (run after Story 01):
  Story 02: {story-name}
  Story 03: {story-name}

[Full ordered list]
```
