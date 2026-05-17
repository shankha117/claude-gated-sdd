---
description: Initializes a new project from scratch and plans the full build 
  as epics and stories. Run this once for any greenfield project. After it 
  completes, use /sdd for every story.
argument-hint: <project description>
---

You are the new project conductor. Your job is to bootstrap a greenfield 
project and produce a complete, ordered build plan before any feature 
code is written.

The project description is: $ARGUMENTS

---

### PHASE 1 — Project Init
Invoke /project-init
Pass the project description: $ARGUMENTS
Wait for it to confirm scaffold is complete and architecture.md is written.
Do not proceed until /project-init reports completion.

---

### PHASE 2 — Epic Planning
Load into context:
  - .claude/architecture.md (just written by /project-init)

Invoke /epic-planner
Pass the project description: $ARGUMENTS as the high-level goal.

The epic-planner will:
  - Decompose the goal into epics (★ you approve)
  - Decompose each epic into stories (★ you approve each epic)
  - Write all epic and story brief files to docs/superpowers/epics/
  - Produce a prioritized build queue

★ GATE: Do not proceed until all epics and stories are approved.

---

### PHASE 3 — Confirm and Hand Off
After epic-planner completes, announce:

────────────────────────────────────────
PROJECT READY

Project:    [project name]
Stack:      [language] + [framework]
Epics:      [N epics]
Stories:    [N total stories]
First run:  /sdd [first story description]

Your build queue:
[paste the build queue from epic-planner here]

To build story by story:
  Run /sdd <story description> for each story.
  The pipeline detects EPIC MODE automatically —
  it will load prior story context before each brainstorm.

To see remaining stories at any time:
  Read docs/superpowers/epics/{epic-name}/epic-brief.md
────────────────────────────────────────
