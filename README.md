# SDD Pipeline — Spec-Driven Development with Claude

A complete, codebase-agnostic pipeline that takes a task description through
requirements → spec → regression analysis → planning → implementation → review
→ verification → commit. Every step is gated. Nothing proceeds without your approval.

---

## Quick Start

| Situation | Command |
|-----------|---------|
| New project from scratch (with a spec) | `/sdd-project <spec or file path>` |
| Dropping into an existing codebase | `/analyze-codebase` then `/sdd <feature>` |
| Adding a feature or fix to an existing project | `/sdd <describe what you want>` |
| Fixing a bug (root cause known) | `/sdd-bugfix <describe the bug>` |

---

## Command Flows

### Flow 1 — `/sdd-project` — New project from scratch

Use this when you have a spec or high-level description of a system to build.
The pipeline selects your tech stack, produces an architecture document, breaks
the project into stories, and then runs the full SDD pipeline for each story in order.

```
Phase 0   Resume Detection       silent: checks architecture.md, project folder,
          |                      story statuses — picks up where it left off
          |
Phase 1   Tech Stack Selection ★ reads spec → identifies components → asks preferences
          |                      per component → validates compatibility → scores 0–10
          |                      → shows Claude's recommendation alongside yours
          |
Phase 2   Architecture HLD     ★ generates .claude/architecture.md from approved stack
          |                      covers: components, layers, data flow, key patterns
          |                      you review and approve before anything else runs
          |
Phase 3   Story Planning       ★ breaks project into ordered stories, each one
          |                      completable in a single SDD session
          |                      writes: project/project-brief.md
          |                              project/dependency-graph.md
          |                      produces build queue showing what's ready to build now
          |
Phase 4   Story Loop             repeats for each story in build-queue order:
          |
          |   Show story card (what to build, acceptance criteria, dependencies)
          | ★ Gate: "Run full SDD for this story? A) Yes / B) Skip / C) Stop"
          |
          |   → requirements-intake
          |   → feature-context  (reads ALL completed stories in this project)
          |   → brainstorm → spec
          |        saved to: project/stories/{story}/specs/
          | ★ Gate: approve spec
          |   → regression-scan
          |   → writing-plans → plan
          |        saved to: project/stories/{story}/plans/
          | ★ Gate: approve plan
          |   → smart-dispatch → implement → code-review → verify → commit
          | ★ Gate: approve commit message
          |   → mark story "complete" in project-brief.md
          |
          └── repeat for next story

Phase 5   Done                   summary: project name, stories completed,
                                 commits, test count
```

★ = approval gate. You explicitly confirm before the pipeline advances.

---

### Flow 2 — `/sdd` — Adding a feature or fix to an existing project

Use this when the project already exists (either built with `/sdd-project` or
an existing codebase analysed with `/analyze-codebase`).

```
Phase 0   Context Detection       silent auto-detect:

          No architecture.md + many source files  → ORPHAN
                                                    run /analyze-codebase first
          No architecture.md + few files          → GREENFIELD
                                                    run /sdd-project first
          architecture.md + project/ exists      → PROJECT MODE
          architecture.md + no project/          → STANDALONE MODE

          In PROJECT MODE:
        ★ Gate: "Detected project {name}. What is this?
            A) New story for this project
            B) Standalone feature (unrelated to the project)
            C) Bug fix → hands off to /sdd-bugfix"

          Working path:
            A → project/stories/{new-story}/specs/ and plans/
            B → docs/superpowers/{feature-name}/specs/ and plans/
          |
Phase 1   Requirements Intake  ★  clarifying questions → brief.md confirmed
          |
Phase 2   Feature Context
          |   PROJECT MODE (Option A): reads ALL completed stories in project/
          |   STANDALONE MODE (Option B): reads only architecture.md
          | ★ Gate: "Context correct? A) Yes / B) Adjust"
          |
Phase 3   Brainstorm + Spec    ★  2-3 approaches proposed → spec approved
          |
Phase 4   Regression Scan         auto-runs after spec → risk-map.md
          |
Phase 5   Planning             ★  spec + risk map → ordered task plan approved
          |
Phase 6   Smart Dispatch          plan → recommendation → feeds dispatch prompt
          |
Phase 7   Implementation          implementer agent(s) execute with TDD
          |
Phase 8   Code Review             verdict: LGTM / NEEDS WORK / BLOCKING
          |
Phase 9   Verification Gate       linter + full test suite must pass
          |
Phase 10  Commit               ★  conventional commit message shown, you approve
                                  If PROJECT MODE: updates project-brief.md
```

★ = approval gate. You explicitly confirm before the pipeline advances.

---

## Pipeline Modes (for `/sdd`)

`/sdd` detects your situation silently before Phase 1 runs.

### PROJECT
**When:** `architecture.md` exists and `docs/superpowers/project/` exists.
**Behavior:** Phase 2 loads all prior story context across the project before brainstorming.
Artifacts written under `docs/superpowers/project/stories/{story-name}/`.
**Use for:** Adding a new story or feature to a project built with `/sdd-project`.

### STANDALONE
**When:** `architecture.md` exists, no project structure present.
**Behavior:** Full pipeline, artifacts written to `docs/superpowers/{feature-name}/`.
**Use for:** Individual features or improvements on an existing codebase not built with `/sdd-project`.

### ORPHAN
**When:** Source files exist but no `architecture.md`.
**Behavior:** Pipeline stops and tells you to run `/analyze-codebase` first.
**Fix:** Run `/analyze-codebase` (~2 min), then re-run `/sdd`.

### GREENFIELD
**When:** No `architecture.md` and fewer than 10 source files.
**Behavior:** Pipeline stops and tells you to run `/sdd-project` first.
**Fix:** Run `/sdd-project <description>`, then use `/sdd` per story.

---

## Commands

### `/sdd-project <spec or file path>`
Full project pipeline from scratch. Takes your spec, selects the tech stack,
produces an architecture document, plans stories, and runs the full SDD pipeline
for each story in order. Resumable — re-running picks up from the first
incomplete story.

### `/sdd <task description>`
The core pipeline for adding features or fixes to an existing project.
Detects your situation (PROJECT / STANDALONE / ORPHAN / GREENFIELD) and
runs the appropriate flow. Everything from requirements to commit in one command.

### `/sdd-bugfix <bug description>`
The fast path for bug fixes when the root cause is already known.
Skips brainstorming and regression scan. Goes directly:

```
Phase 1   Requirements Intake  ★  brief confirmed, classified as Bug Fix
Phase 2   Planning             ★  plan approved
Phase 3   Smart Dispatch          dispatch table produced
Phase 4   Implementation          mandatory regression test included
Phase 5   Code Review             verdict gate
Phase 6   Verification            linter + test suite
Phase 7   Commit               ★  message approved
```

### `/analyze-codebase`
Scans an existing codebase and produces a structured architecture snapshot.
Writes `.claude/architecture.md` and updates the Stack section in `CLAUDE.md`.
Run once when starting work on any existing project.
Re-run if more than ~20 files have changed since the last snapshot.

---

## Phase Details

### Phase 1 — Requirements Intake
Invokes `/requirements-intake`. Asks clarifying questions one at a time
(max 4). Produces `docs/session/brief.md` with:
- Problem statement
- Acceptance criteria (specific and testable)
- Explicit in-scope / out-of-scope lists
- Affected modules
- Constraints

You confirm the brief before anything else runs.

### Phase 2 — Feature Context (PROJECT MODE only)
Invokes `/feature-context`. Scans all completed story folders under
`docs/superpowers/project/stories/` and extracts:
- What was built in each story
- Key technical decisions already made
- Patterns and conventions already established
- Open questions carried forward
- Constraints the current story must respect

This prevents session amnesia across multi-story projects. The brainstorm
starts with full project context rather than treating each story as a blank slate.

### Phase 3 — Brainstorm and Spec
Invokes `superpowers:brainstorming`. Explores the codebase and proposes 2–3
implementation approaches with tradeoffs. You pick one.

You approve the spec before it is written. The spec is saved under the
working path determined by the mode.

### Phase 4 — Regression Scan
Invokes `/regression-scan`. No user gate — runs automatically after spec approval.
For every file the spec touches, it finds:
- All callers and importers
- All existing tests that cover it
- All exposed API contracts
- All DB models or migrations

Produces `docs/session/risk-map.md` classifying each touch point as
HIGH / MEDIUM / LOW risk. This feeds directly into the planning phase.

### Phase 5 — Planning
Invokes `superpowers:writing-plans` with the approved spec and risk map as context.
Produces an ordered task plan. High-risk files from the regression scan are
scheduled last within the plan.

You approve the plan before implementation starts.

### Phase 6 — Smart Dispatch
Invokes `/smart-dispatch`, which analyzes task dependencies in the approved plan
and produces a dispatch recommendation: SEQUENTIAL, SUBAGENTS, or MIXED.

| smart-dispatch recommendation | Execution |
|-------------------------------|-----------|
| SEQUENTIAL | Single implementer agent, tasks in order |
| SUBAGENTS | N implementer agents in parallel, each owns its files |
| MIXED | Parallel first, then sequential for dependent tasks |

| Rule | Condition | Recommendation |
|------|-----------|----------------|
| 1 | All tasks depend on each other | SEQUENTIAL |
| 2 | 2+ task groups are fully independent | SUBAGENTS |
| 3 | Mixed dependencies | MIXED |
| 4 | Any task touches a HIGH RISK file | That task scheduled last |

### Phase 7 — Implementation
The `implementer` agent executes the approved plan. For each task:
1. Reads the task spec completely
2. Writes the failing test, runs it, confirms the right failure
3. Writes the minimum implementation to pass
4. Runs linter, fixes errors
5. Commits with conventional format referencing the plan step
6. Reports: task N complete, test passing, linter clean, commit hash

### Phase 8 — Code Review
The `code-reviewer` agent reviews the diff against the approved spec and risk map.
Read-only. Produces one of three verdicts:

| Verdict | Meaning | Pipeline action |
|---------|---------|-----------------|
| LGTM | All AC met, tests solid, no issues | Advance to verification |
| NEEDS WORK | Non-blocking issues found | You decide: fix now or proceed |
| BLOCKING | Must-fix issues found | Loops back to implementation |

### Phase 9 — Verification Gate
Runs linter and full test suite. Not just the new tests — the complete suite.

| Result | Pipeline action |
|--------|-----------------|
| PASS | Advance to commit |
| WARN | You decide: proceed or fix |
| BLOCK | Loops back to implementation with failure output as context |

### Phase 10 — Commit
Generates a conventional commit message with the spec title, satisfied acceptance
criteria, and `Co-Authored-By` attribution. You see the message and approve it
before the commit runs.

---

## Skills Reference

| Skill | Invoked by | What it does |
|-------|-----------|--------------|
| `/tech-stack-selector` | `/sdd-project` Phase 1 | Identifies components from spec, asks preferences, validates and scores choices, shows recommendation |
| `/story-planner` | `/sdd-project` Phase 3 | Breaks project into ordered stories, writes project-brief.md and dependency-graph.md |
| `/requirements-intake` | `/sdd` Phase 1, `/sdd-bugfix` Phase 1 | Clarifying questions → `brief.md` |
| `/regression-scan` | `/sdd` Phase 4 | Maps regression risk from spec → `risk-map.md` |
| `/smart-dispatch` | `/sdd` Phase 6, `/sdd-bugfix` Phase 3 | Dependency analysis → dispatch recommendation |
| `/feature-context` | `/sdd` Phase 2 (PROJECT MODE), `/sdd-project` Story Loop | Loads all prior story context before brainstorm |
| `/analyze-codebase` | Manually | Codebase discovery → `architecture.md` + CLAUDE.md update |

---

## Agents Reference

### `implementer`
Scoped execution worker. Receives a specific task list from the dispatch table
and executes using strict TDD. Only touches files in its assigned scope.
Reports pass/fail evidence after every task. Never expands scope silently.

### `code-reviewer`
Read-only review agent. Diffs the implementation against the approved spec and
risk map. Produces a structured verdict (LGTM / NEEDS WORK / BLOCKING) with
file:line references for every issue. Never edits files.

---

## Rules (Always Enforced)

| Rule file | What it enforces |
|-----------|-----------------|
| `karpathy-principles.md` | Think before coding. Simplicity first. Surgical changes only. Verify goals, not just execution. |
| `code-quality.md` | No dead code. Black + Pylint (Python) or ESLint (JS/TS) must pass before any commit. |
| `testing.md` | TDD contract: failing test first, then implementation. Every bug fix needs a regression test. |
| `git.md` | Conventional commits. Branch naming. One logical change per commit. Never commit broken tests. |
| `no-secrets.md` | No credentials in files. No hardcoded connection strings. No logging of sensitive values. |

---

## Artifacts Written Per Session

```
.claude/
  architecture.md             Written by /sdd-project Phase 2 (HLD) or /analyze-codebase

docs/session/                 Per-session working files (overwritten each run)
  brief.md                    Requirements brief (Phase 1)
  risk-map.md                 Regression risk map (Phase 4)
  dispatch-table.md           Agent dispatch table (Phase 6)

docs/superpowers/
  project/
    project-brief.md          Story list, statuses, build order
    dependency-graph.md       Story dependency graph and parallel opportunities
    stories/
      {story-name}/
        story-brief.md        Story scope, acceptance criteria, dependencies
        specs/                Approved spec (brainstorm phase)
        plans/                Approved plan (planning phase)

  {feature-name}/             Standalone feature artifacts (/sdd STANDALONE MODE)
    specs/
    plans/
```

---

## Project Structure

```
.claude/
  architecture.md                   Codebase snapshot (written on first run)
  rules/
    karpathy-principles.md
    code-quality.md
    testing.md
    git.md
    no-secrets.md
  skills/
    tech-stack-selector/SKILL.md    Tech stack selection and scoring protocol
    story-planner/SKILL.md          Story decomposition protocol
    analyze-codebase/SKILL.md       Codebase discovery protocol
    requirements-intake/SKILL.md    Requirements clarification protocol
    regression-scan/SKILL.md        Regression risk mapping protocol
    smart-dispatch/SKILL.md         Agent dispatch decision protocol
    feature-context/SKILL.md        Prior story context loading protocol
  agents/
    implementer.md                  Scoped TDD implementation worker
    code-reviewer.md                Read-only review agent
  commands/
    sdd-project.md                  Full project pipeline (tech stack → stories → SDD loop)
    sdd.md                          Feature/fix pipeline (10 phases)
    sdd-bugfix.md                   Fast-path bug fix pipeline (7 phases)

docs/
  session/                          Per-session artifacts (brief, risk map, dispatch)
  superpowers/
    project/                        Project artifacts (PROJECT MODE)
    {feature-name}/                 Feature artifacts (STANDALONE MODE)
```

---

## Design Principles

**Gates before code.** Every phase that makes a design decision requires your
explicit approval before the next phase runs. You cannot accidentally skip
requirements intake or jump straight to implementation.

**Evidence, not assertion.** The implementer must show test output and linter
output after every task. "It should work" is never acceptable.

**Spec is the contract.** Implementation is measured against the approved spec,
not against what seemed reasonable at the time. The code reviewer checks AC
compliance explicitly.

**Regression-first planning.** The plan is generated with the risk map already
loaded. High-risk changes are scheduled last, not first.

**Context carries forward.** In PROJECT MODE, all prior story specs and plans
are loaded before every brainstorm. Decisions made in Story 01 constrain and
inform Story 07. The pipeline does not suffer from session amnesia.

**Architecture before stories.** In `/sdd-project`, the tech stack and
architecture document are approved before a single story is planned. Stories
are decomposed from a known foundation, not the other way around.

**Scope is surgical.** Each implementer agent owns only the files in its
dispatch assignment. Touching files outside scope is a protocol violation.
