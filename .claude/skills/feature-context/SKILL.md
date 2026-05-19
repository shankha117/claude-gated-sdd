---
name: feature-context
description: Loads prior story context before a brainstorm session. Reads all
  completed story folders under docs/superpowers/project/stories/, extracts
  key decisions, patterns, and open questions, and produces a prior work summary
  in memory. Called by /sdd-project story loop and /sdd PROJECT MODE before
  brainstorming. Prevents session amnesia across multi-story projects.
---

# Feature Context Protocol

## Phase 1 — Locate Project Folder

Read the current story-name from the caller.
Navigate to: `docs/superpowers/project/`

If `docs/superpowers/project/` does not exist:
  Report: "No project folder found at docs/superpowers/project/.
  This skill requires a project initialised with /sdd-project."
  Stop and return to the caller.

## Phase 2 — Load Project Brief

Read `docs/superpowers/project/project-brief.md`.
Extract:
  - Project name
  - Total story count
  - Status of each story (not started / in progress / complete / skipped)

Read `docs/superpowers/project/dependency-graph.md`.
Extract:
  - Which stories are prerequisites for the current story
  - Which stories the current story feeds into

## Phase 3 — Scan Completed Stories

For every subdirectory in `docs/superpowers/project/stories/`:

  Skip if: the subdirectory name matches the current story-name.
  Skip if: story status in project-brief.md is "not started" or "skipped".

  For each story with status "complete":
    Read `story-brief.md` (first 30 lines only — token efficient)
    Read the most recent file in `specs/` (first 20 lines only)
    Read the most recent file in `plans/` (first 15 lines only)

    Extract:
      - What was built (from story-brief.md "What to Build" section)
      - Key technical decisions made (from spec and plan headers)
      - Patterns introduced (file names, class names, conventions)
      - Anything marked as TODO, open question, or follow-up

## Phase 4 — Produce Prior Work Summary

Compose a structured summary in memory. Do NOT write this to disk.

If no stories have status "complete" (this is the foundation story):

```
PRIOR WORK SUMMARY
Project: {project-name}
Current story: {story-name}
Stories completed: 0 of {M}

No completed stories yet. This is the foundation story.

Constraints for current story:
  - Patterns chosen here carry forward to all subsequent stories.
  - Establish the base project structure, naming conventions, and
    module layout that the rest of the project will follow.
  - Refer to .claude/architecture.md for the approved tech stack.
```

If one or more stories are complete:

```
PRIOR WORK SUMMARY
Project: {project-name}
Current story: {story-name}
Stories completed: {N} of {M}

Completed stories:
  ✓ {story-name}: [one sentence — what was built]
  ✓ {story-name}: [one sentence — what was built]
  ○ {story-name}: [current — in progress]
  · {story-name}: [not started]

Key decisions already made:
  - [decision]: [story where it was made]
  - [decision]: [story where it was made]

Patterns already established:
  - [pattern or convention]: [file or story where it lives]

Prerequisites for current story:
  - [story-name]: [what it provides that this story needs]

Open questions carried forward:
  - [question from a prior story, if any]

Constraints for current story:
  - [must not break X]
  - [must conform to pattern Y established in story Z]
```

## Phase 5 — Return to Caller

Pass the prior work summary back to the caller.

Do NOT invoke brainstorming or any other skill.
Brainstorming is the caller's responsibility.
