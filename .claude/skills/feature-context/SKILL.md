---
name: feature-context
description: Loads prior work context when running inside an epic. Scans the 
  epic folder for completed stories, extracts key decisions and open questions, 
  and produces a prior work summary. Invoked automatically by /sdd in EPIC MODE 
  before brainstorming. Prevents amnesia across multi-story epics.
---

# Feature Context Protocol

## Phase 1 — Locate Epic Folder
Read the epic name and story name passed by the /sdd command.
Navigate to: docs/superpowers/epics/{epic-name}/

If this folder does not exist:
  Report: "Epic folder not found for '{epic-name}'. 
  Check the epic name or run /new-project to initialize."
  Stop and return to /sdd.

## Phase 2 — Load Epic Brief
Read: docs/superpowers/epics/{epic-name}/epic-brief.md
Extract:
  - Epic goal (one sentence)
  - Total story count
  - Completion status of each story

Read: docs/superpowers/epics/{epic-name}/dependency-graph.md
Extract:
  - Which stories are prerequisites for the current story
  - Which stories depend on the current story completing

## Phase 3 — Scan Completed Stories
For each story folder in docs/superpowers/epics/{epic-name}/stories/:
  If the story folder is not the current story:
    Read the story-brief.md (first 30 lines only — token efficient)
    Read the most recent spec file header (first 20 lines only)
    Read the most recent plan file header (first 15 lines only)
    Extract:
      - What was built
      - Key technical decisions made
      - Patterns introduced
      - Anything explicitly marked as TODO or open question

## Phase 4 — Produce Prior Work Summary
Write a structured summary in memory (do not write to disk):

```
PRIOR WORK SUMMARY
Epic: {epic-name}
Current story: {story-name}
Stories completed: [N of total]

Completed stories:
  ✓ {story-name}: [one sentence — what was built]
  ✓ {story-name}: [one sentence — what was built]
  ○ {story-name}: [current — in progress]
  · {story-name}: [not started]

Key decisions already made:
  - [decision]: [where it was made, which story]
  - [decision]: [where it was made, which story]

Patterns already established:
  - [pattern]: [file where it lives]

Prerequisites for current story:
  - [story]: [what it provides that current story needs]

Open questions carried forward:
  - [question from prior story]

Constraints for current story:
  - [anything the current story must not break or must conform to]
```

## Phase 5 — Return to Pipeline
Pass the prior work summary back to the /sdd command as context.
The /sdd command will present it to the user for confirmation before brainstorming.
Do not invoke brainstorming directly — that is the /sdd command's job.
