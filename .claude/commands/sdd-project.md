---
description: Full project pipeline from scratch. Takes a spec or high-level
  description, selects the tech stack, generates architecture.md, plans stories,
  then runs the full SDD pipeline for each story in order. Resumable — re-running
  picks up from the first incomplete story.
argument-hint: <path to spec file, or inline description>
---

You are the sdd-project pipeline conductor. Your job is to invoke each phase
in order, pause at approval gates, and resume correctly if re-run mid-project.

Never skip a gate. Never proceed without explicit user confirmation at ★ steps.

The input is: $ARGUMENTS

---

### PHASE 0 — Resume Detection (runs before everything else, silently)

**Determine project display name:**
If $ARGUMENTS is a file path: use the filename without extension, converted to
kebab-case (e.g. `my-api-spec.md` → `my-api`).
If $ARGUMENTS is an inline description: ask once:
  "What should this project be called? (one word or kebab-case slug)"
Store this as {project-name} for the rest of the session.

Run these checks silently:

Check 1: Does `.claude/architecture.md` exist?
  Command: ls .claude/architecture.md 2>/dev/null

Check 2: Does `docs/superpowers/project/` exist?
  Command: ls -d docs/superpowers/project/ 2>/dev/null

Apply this logic:

IF architecture.md does NOT exist:
  → Continue from Phase 1 (full pipeline)

IF architecture.md EXISTS AND docs/superpowers/project/ does NOT exist:
  → Skip to Phase 3 (story planning only)
  → Announce: "architecture.md found — skipping tech stack selection."

IF architecture.md EXISTS AND docs/superpowers/project/ EXISTS:
  → Skip to Phase 4 (story loop — resume mode)
  → Read docs/superpowers/project/project-brief.md
  → Find the first story with status "not started"
  → If ALL stories are "complete": announce project complete and stop
  → Announce: "Resuming project {project-name} from story {story-name}."

After detection, announce:

────────────────────────────────────────
SDD-PROJECT: {project-name}
Mode: [FULL / SKIP-TO-STORIES / RESUME]
Starting from: [Phase N — description]
────────────────────────────────────────

---

### PHASE 1 — Tech Stack Selection

Invoke /tech-stack-selector
Pass: the spec content (read the file if $ARGUMENTS is a path; use inline text otherwise)

Wait for the skill to complete and return the approved tech stack record.

★ GATE: Tech stack approval is handled inside the skill.
Do not proceed until the skill reports completion with an approved stack.

---

### PHASE 2 — Architecture Document

Using the approved tech stack record from Phase 1 and the spec content,
generate `.claude/architecture.md`.

Use this exact schema:

```
# Architecture: {project-name}
Generated: {YYYY-MM-DD}
Source: /sdd-project HLD phase

## Stack
Language:       {language}
Framework:      {framework}
Database:       {database or "none"}
Auth:           {auth approach or "none"}
Infrastructure: {docker details or "none"}
Test runner:    {test framework}
Linter:         {linter}

## Components
{component-name}: {one sentence — what it is responsible for}
{component-name}: {one sentence — what it is responsible for}

## Data Flow
{2-4 sentences describing how data moves between components}

## Key Patterns
{bullet list of patterns the implementer must follow}

## Entry Points
{list of main entry points}

## Integration Points
{external services, APIs, queues this project connects to — "None" if absent}
```

After writing the file, show the user its full contents.

★ GATE: Ask:
"architecture.md written. Please review it.
  A) Looks correct — proceed to story planning
  B) Edit [section] — describe what to change"

If B: make the change, show the updated section, ask again.
Do not proceed until A is selected.

---

### PHASE 3 — Story Planning

Invoke /story-planner
Pass: the spec content and `.claude/architecture.md`

Wait for the skill to complete. Confirm these files exist before continuing:
- docs/superpowers/project/project-brief.md
- docs/superpowers/project/dependency-graph.md
- At least one docs/superpowers/project/stories/*/story-brief.md

★ GATE: Story approval is handled inside the skill.
Do not proceed until story-planner reports completion with all files written.

Read the build queue returned by story-planner.

---

### PHASE 4 — Story Loop

Read the build queue from docs/superpowers/project/dependency-graph.md.
Identify the first story with status "not started" in project-brief.md.

For each story in build-queue order where status is "not started":

**4a. Show story card**

Read docs/superpowers/project/stories/{story-name}/story-brief.md

Display:
────────────────────────────────────────
STORY {N} of {M}: {story-name}

What to build: {from story-brief.md}

Acceptance criteria:
  {from story-brief.md}

Depends on: {from story-brief.md}
────────────────────────────────────────

★ GATE: Ask:
"Ready to run the full SDD pipeline for this story?
  A) Yes — start the pipeline
  B) Skip — mark as skipped, move to next story
  C) Stop — exit the project loop here"

If B: update story status to "skipped" in project-brief.md. Move to next story.
If C: exit the loop. Announce which stories remain.
If A: continue below.

**4b. Requirements Intake**

Invoke /requirements-intake
Pass: the story-brief.md content as the task description.
Wait for brief.md to be confirmed by the user.
Confirmed brief location: docs/session/brief.md

**4c. Feature Context**

Invoke /feature-context
Pass: current story-name
The skill reads all completed stories in docs/superpowers/project/stories/
Wait for the prior work summary.

★ GATE: Show the prior work summary.
Ask: "Context correct?
  A) Yes — proceed to brainstorm
  B) Something is wrong — describe the issue"

If B: investigate the issue. Correct it if possible, then re-run /feature-context.

**4d. Load context and brainstorm**

Load into context:
  - .claude/architecture.md
  - docs/session/brief.md
  - Prior work summary from /feature-context

Invoke superpowers:brainstorming
Output target for spec: docs/superpowers/project/stories/{story-name}/specs/

★ GATE: Wait for the user to pick an approach and approve the spec.
Do not proceed until spec is approved and written.

**4e. Regression Scan**

Invoke /regression-scan
Runs automatically after spec approval — no user gate.
Wait for completion and confirm risk-map.md is written.

**4f. Planning**

Load into context:
  - The approved spec file
  - docs/session/risk-map.md

Invoke superpowers:writing-plans
Output target for plan: docs/superpowers/project/stories/{story-name}/plans/

★ GATE: Wait for the user to approve the plan.
Do not proceed until plan is approved.

**4g. Smart Dispatch**

Invoke /smart-dispatch to analyse the plan.
Feed the recommendation into Superpowers' dispatch prompt:
  SEQUENTIAL → answer A (inline)
  SUBAGENTS  → answer B (subagent-driven)
  MIXED      → answer B, manage sequential steps within subagent context

**4h. Implementation**

Run implementation per smart-dispatch recommendation.
Wait for all implementer agents to report completion.

**4i. Code Review**

Invoke the code-reviewer agent.
Wait for verdict.

If LGTM: continue to 4j.
If NEEDS WORK:
  ★ GATE: Show items. Ask: "Address before verification? Y / N / specific items only"
  If Y or specific: loop back to implementer with comments.
If BLOCKING:
  Inject BLOCKING comments. Loop back to 4h.
  Do not continue until a non-blocking review is received.

**4j. Verification**

Invoke superpowers:verification-before-completion

If PASS: continue to 4k.
If WARN:
  ★ GATE: Show warnings. Ask: "Proceed with warnings? Y / N"
If BLOCK:
  Inject failing output. Loop back to 4h.
  Do not continue until verification passes.

**4k. Commit**

Invoke superpowers:finishing-a-development-branch

★ GATE: Show commit message.
Ask: "Approve this commit?
  A) Yes and commit
  B) Edit message
  C) Cancel"

Do not commit without A.

**4l. Update story status**

Update docs/superpowers/project/project-brief.md:
Change the current story's status from "not started" → "complete".

Announce:
────────────────────────────────────────
STORY COMPLETE: {story-name}
Committed: {commit hash}
Tests: {X passed}
Remaining: {N stories left}
────────────────────────────────────────

Move to the next story in the build queue. Repeat from 4a.

---

### PHASE 5 — Project Complete

After all stories are complete or the loop exits, announce:

────────────────────────────────────────
SDD-PROJECT COMPLETE

Project:  {project-name}
Stories:  {N} completed  {M} skipped
Commits:  {list of commit hashes, one per line}
Tests:    {total passed across all stories}
────────────────────────────────────────
