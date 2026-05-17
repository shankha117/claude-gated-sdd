# SDD Pipeline — Spec-Driven Development with Claude

A complete, codebase-agnostic pipeline that takes a task description through
requirements → spec → regression analysis → planning → implementation → review
→ verification → commit. Every step is gated. Nothing proceeds without your approval.

---

## Quick Start

| Situation | Command |
|-----------|---------|
| New project from scratch | `/new-project <describe your project>` |
| Dropping into an existing codebase | `/analyze-codebase` then `/sdd <feature>` |
| Building a feature | `/sdd <describe what you want to build>` |
| Fixing a bug (root cause known) | `/sdd-bugfix <describe the bug>` |

---

## How the Pipeline Works

`/sdd` is the core command. It runs up to 10 phases in sequence, pausing at
approval gates (marked ★) before proceeding.

```
Phase 0   Context Detection       silent auto-detect: STANDALONE / EPIC / ORPHAN / GREENFIELD
   |
Phase 1   Requirements Intake  ★  clarifying questions → brief.md
   |
Phase 2   Brainstorm + Spec    ★  2-3 approaches proposed → spec approved
   |      (Epic mode: loads prior story context first)
Phase 3   Regression Scan        auto-runs after spec → risk-map.md
   |
Phase 4   Planning             ★  spec + risk map → ordered task plan approved
   |
Phase 5   Smart Dispatch          plan → recommendation → feeds Superpowers' dispatch prompt
   |
Phase 6   Implementation          implementer agent(s) execute with TDD
   |
Phase 7   Code Review             code-reviewer verdict: LGTM / NEEDS WORK / BLOCKING
   |
Phase 8   Verification Gate       linter + full test suite must pass
   |
Phase 9   Commit               ★  conventional commit message shown, you approve
```

★ = approval gate. You explicitly confirm before the pipeline advances.

---

## Pipeline Modes

`/sdd` detects your situation silently before Phase 1 runs.

### STANDALONE
**When:** `architecture.md` exists, no epic structure present.
**Behavior:** Full pipeline, artifacts written to `docs/superpowers/{feature-name}/`.
**Use for:** Individual features or improvements on an existing codebase.

### EPIC
**When:** `architecture.md` exists and `docs/superpowers/epics/` has at least one subdirectory.
**Behavior:** Phase 2 loads prior story context before brainstorming. Artifacts
written under `docs/superpowers/epics/{epic-name}/stories/{story-name}/`.
**Use for:** Building story N of a multi-story project already planned with `/new-project`.

### ORPHAN
**When:** Source files exist but no `architecture.md`.
**Behavior:** Pipeline stops and tells you to run `/analyze-codebase` first.
**Fix:** Run `/analyze-codebase` (~2 min), then re-run `/sdd`.

### GREENFIELD
**When:** No `architecture.md` and fewer than 10 source files.
**Behavior:** Pipeline stops and tells you to run `/new-project` first.
**Fix:** Run `/new-project <description>`, then use `/sdd` per story.

---

## Commands

### `/sdd <task description>`
The full pipeline. Use for any feature or improvement on an existing codebase.
Everything from requirements to commit in one command.

### `/sdd-bugfix <bug description>`
The fast path for bug fixes when the root cause is already known.
Skips brainstorming and regression scan. Goes directly:

```
Phase 1   Requirements Intake  ★  brief confirmed, classified as Bug Fix
Phase 2   Planning             ★  plan approved
Phase 3   Smart Dispatch       ★  dispatch table approved
Phase 4   Implementation          mandatory regression test included
Phase 5   Code Review             verdict gate
Phase 6   Verification            linter + test suite
Phase 7   Commit               ★  message approved
```

### `/new-project <project description>`
Bootstraps a greenfield project and produces a complete ordered build plan
before any feature code is written. Two phases:

1. **Project Init** — asks 5 questions (type, stack, database, integrations,
   patterns), proposes a folder structure, scaffolds minimal boilerplate,
   writes `architecture.md` and updates the CLAUDE.md stack section.

2. **Epic Planning** — decomposes the project goal into 2–5 epics and each epic
   into 3–7 stories, writes all brief files to `docs/superpowers/epics/`, and
   produces a prioritized build queue showing which stories are ready to build now.

After `/new-project` completes, run `/sdd <story description>` for each story.
The pipeline auto-detects EPIC MODE and loads prior story context automatically.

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

### Phase 2 — Brainstorm and Spec
Invokes `superpowers:brainstorming`. Explores the codebase and proposes 2–3
implementation approaches with tradeoffs. You pick one.

In EPIC MODE, `/feature-context` runs first: it scans completed story folders
to extract prior decisions, established patterns, open questions, and
dependency constraints — so the brainstorm starts with full project context
rather than treating each story as a blank slate.

You approve the spec before it is written. The spec is saved under the
working path determined by the mode.

### Phase 3 — Regression Scan
Invokes `/regression-scan`. No user gate — runs automatically after spec approval.
For every file the spec touches, it finds:
- All callers and importers
- All existing tests that cover it
- All exposed API contracts
- All DB models or migrations

Produces `docs/session/risk-map.md` classifying each touch point as
HIGH / MEDIUM / LOW risk. This feeds directly into the planning phase.

### Phase 4 — Planning
Invokes `superpowers:writing-plans` with the approved spec and risk map as context.
Produces an ordered task plan. High-risk files from the regression scan are
scheduled last within the plan.

You approve the plan before implementation starts.

### Phase 5 — Smart Dispatch
Invokes `/smart-dispatch`, which analyzes task dependencies in the approved plan
and produces a dispatch recommendation: SEQUENTIAL, SUBAGENTS, or MIXED.

That recommendation is then passed directly to Superpowers' native dispatch
prompt — specifically as the answer to its "inline or subagent?" question:

| smart-dispatch recommendation | Answer to Superpowers |
|-------------------------------|----------------------|
| SEQUENTIAL | A — inline (single agent, sequential) |
| SUBAGENTS | B — subagent-driven (parallel execution) |
| MIXED | B — subagent-driven, with sequential steps managed within subagent context |

There is no separate dispatch approval gate. `smart-dispatch` is an advisor that
feeds Superpowers' own execution decision — not a second dispatch system running
alongside it. The recommendation logic is:

| Rule | Condition | Recommendation |
|------|-----------|----------------|
| 1 | All tasks depend on each other | SEQUENTIAL |
| 2 | 2+ task groups are fully independent | SUBAGENTS |
| 3 | Mixed dependencies | MIXED |
| 4 | Any task touches a HIGH RISK file | That task scheduled last, regardless of mode |

### Phase 6 — Implementation
The `implementer` agent executes the approved plan. For each task:
1. Reads the task spec completely
2. Writes the failing test, runs it, confirms the right failure
3. Writes the minimum implementation to pass
4. Runs linter, fixes errors
5. Commits with conventional format referencing the plan step
6. Reports: task N complete, test passing, linter clean, commit hash

If the dispatch mode is SUBAGENTS, multiple implementer agents run simultaneously,
each owning only its assigned files — zero file conflicts by design.

### Phase 7 — Code Review
The `code-reviewer` agent reviews the diff against the approved spec and risk map.
It is read-only and produces one of three verdicts:

| Verdict | Meaning | Pipeline action |
|---------|---------|-----------------|
| LGTM | All AC met, tests solid, no issues | Advance to verification |
| NEEDS WORK | Non-blocking issues found | You decide: fix now or proceed |
| BLOCKING | Must-fix issues found | Loops back to implementation automatically |

### Phase 8 — Verification Gate
Runs linter and full test suite. Not just the new tests — the complete suite.

| Result | Pipeline action |
|--------|-----------------|
| PASS | Advance to commit |
| WARN | You decide: proceed or fix |
| BLOCK | Loops back to implementation with failure output as context |

### Phase 9 — Commit
Generates a conventional commit message with the spec title, satisfied acceptance
criteria, and `Co-Authored-By` attribution. You see the message and approve it
before the commit runs.

---

## Skills Reference

Skills are invoked by phases of the pipeline. You can also invoke them directly.

| Skill | Invoked by | What it does |
|-------|-----------|--------------|
| `/requirements-intake` | `/sdd` Phase 1, `/sdd-bugfix` Phase 1 | Clarifying questions → `brief.md` |
| `/regression-scan` | `/sdd` Phase 3 | Maps regression risk from spec → `risk-map.md` |
| `/smart-dispatch` | `/sdd` Phase 5, `/sdd-bugfix` Phase 3 | Dependency analysis → recommendation fed into Superpowers' dispatch prompt |
| `/feature-context` | `/sdd` Phase 2 (EPIC MODE only) | Loads prior story context before brainstorm |
| `/analyze-codebase` | Manually | Codebase discovery → `architecture.md` + CLAUDE.md update |
| `/epic-planner` | `/new-project` Phase 2 | Decomposes project into epics and stories |
| `/project-init` | `/new-project` Phase 1 | Scaffolds new project, writes `architecture.md` |

---

## Agents Reference

Agents are specialized workers invoked by pipeline phases.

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

These rules are loaded into every session and apply to all work.

| Rule file | What it enforces |
|-----------|-----------------|
| `karpathy-principles.md` | Think before coding. Simplicity first. Surgical changes only. Verify goals, not just execution. |
| `code-quality.md` | No dead code. Black + Pylint (Python) or ESLint (JS/TS) must pass before any commit. |
| `testing.md` | TDD contract: failing test first, then implementation. Every bug fix needs a regression test. |
| `git.md` | Conventional commits. Branch naming. One logical change per commit. Never commit broken tests. |
| `no-secrets.md` | No credentials in files. No hardcoded connection strings. No logging of sensitive values. |

---

## Artifacts Written Per Session

Each `/sdd` run writes a set of session files. These are context passed between phases.

```
docs/session/
  brief.md              Requirements brief (Phase 1)
  risk-map.md           Regression risk map (Phase 3)
  dispatch-table.md     Agent dispatch table (Phase 5)

docs/superpowers/
  {feature-name}/
    specs/              Approved spec (Phase 2, STANDALONE)
    plans/              Approved plan (Phase 4, STANDALONE)

  epics/
    {epic-name}/
      epic-brief.md     Epic goal, story list, status table
      dependency-graph.md Story build order and parallel opportunities
      stories/
        {story-name}/
          story-brief.md    Story scope and acceptance criteria
          specs/            Approved spec (Phase 2, EPIC MODE)
          plans/            Approved plan (Phase 4, EPIC MODE)

.claude/
  architecture.md       Codebase snapshot (written by /analyze-codebase or /project-init)
```

---

## Project Structure

```
.claude/
  CLAUDE.md                         Root working guide (auto-updated by /analyze-codebase)
  architecture.md                   Codebase snapshot (written on first analysis)
  rules/
    karpathy-principles.md          Think-first, simplicity, surgical changes
    code-quality.md                 Linter and formatter gates
    testing.md                      TDD contract and coverage requirements
    git.md                          Conventional commits and branch discipline
    no-secrets.md                   Credential guardrails
  skills/
    analyze-codebase/SKILL.md       Codebase discovery protocol
    requirements-intake/SKILL.md    Requirements clarification protocol
    regression-scan/SKILL.md        Regression risk mapping protocol
    smart-dispatch/SKILL.md         Agent dispatch decision protocol
    feature-context/SKILL.md        Prior story context loading protocol
    epic-planner/SKILL.md           Epic and story decomposition protocol
    project-init/SKILL.md           Greenfield scaffold protocol
  agents/
    implementer.md                  Scoped TDD implementation worker
    code-reviewer.md                Read-only review agent
  commands/
    sdd.md                          Full SDD pipeline (9 phases)
    sdd-bugfix.md                   Fast-path bug fix pipeline (7 phases)
    new-project.md                  Greenfield project bootstrap

docs/
  session/                          Per-session artifacts (brief, risk map, dispatch)
  superpowers/
    epics/                          Epic and story artifacts (EPIC MODE)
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

**Context carries forward.** In EPIC MODE, prior story context is loaded before
every brainstorm. Decisions made in Story 01 constrain and inform Story 04.
The pipeline does not suffer from session amnesia.

**Scope is surgical.** Each implementer agent owns only the files in its
dispatch assignment. Touching files outside scope is a protocol violation.
