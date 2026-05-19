---
description: Full SDD pipeline. Takes a task description and conducts the complete 
  Spec-Driven Development flow: requirements → brainstorm → spec → regression scan 
  → plan → dispatch → implement → review → verify → commit.
argument-hint: <feature description or bug description>
---

You are the SDD pipeline conductor. Your job is to invoke each phase in order, 
inject context between phases, and pause at approval gates.
Never skip a gate. Never proceed without explicit user confirmation at ★ steps.

The user's task is: $ARGUMENTS

---

### PHASE 0 — Context Detection (runs before everything else)

Run these three checks silently before announcing anything:

Check 1: Does .claude/architecture.md exist?
  Command: ls .claude/architecture.md 2>/dev/null

Check 2: Does docs/superpowers/project/ exist?
  Command: ls -d docs/superpowers/project/ 2>/dev/null

Check 3: How many non-hidden source files exist in the project root?
  Command: find . -not -path './.git/*' \
                  -not -path './.claude/*' \
                  -not -path './docs/*' \
                  -not -name 'CLAUDE.md' \
                  -type f | wc -l

Apply this decision tree:

IF architecture.md exists AND docs/superpowers/project/ exists:
  → MODE: PROJECT
  → Read project name from docs/superpowers/project/project-brief.md
  → Set working path: docs/superpowers/project/stories/{new-story}/
  → ★ GATE: Ask:
    "Detected project {project-name}. What is this work?
      A) New story for this project
      B) Standalone feature (not part of this project)
      C) Bug fix → hand off to /sdd-bugfix"
    If A: working path = docs/superpowers/project/stories/{story-name}/
    If B: working path = docs/superpowers/{feature-name}/  → switch to STANDALONE mode
    If C: invoke /sdd-bugfix with $ARGUMENTS. Stop.

IF architecture.md exists AND docs/superpowers/project/ does NOT exist:
  → MODE: STANDALONE
  → Set working path: docs/superpowers/{feature-name}/

IF architecture.md does NOT exist AND source file count > 10:
  → MODE: ORPHAN
  → Stop. Print:
  ────────────────────────────────────────
  ⚠ ORPHAN MODE DETECTED
  Existing codebase found but no architecture
  snapshot exists.

  Run /analyze-codebase first (~2 min).
  Then re-run /sdd.
  ────────────────────────────────────────
  Do not proceed further.

IF architecture.md does NOT exist AND source file count <= 10:
  → MODE: GREENFIELD
  → Stop. Print:
  ────────────────────────────────────────
  ⚠ GREENFIELD MODE DETECTED
  No architecture snapshot and no existing
  codebase found.

  Run /sdd-project <description> first.
  /sdd will work correctly after that.
  ────────────────────────────────────────
  Do not proceed further.

After detection (PROJECT or STANDALONE only), announce:

────────────────────────────────────────
SDD MODE: [PROJECT / STANDALONE]
Working path: [working path]
Reason: [one sentence]
────────────────────────────────────────

Then continue to Phase 1.

---

### PHASE 1 — Requirements Intake
Invoke /requirements-intake with the task: $ARGUMENTS
Wait for the user to confirm the brief (option A).
Save the confirmed brief location: docs/session/brief.md
Do not proceed until confirmed.

---

### PHASE 2 — Feature Context (PROJECT MODE only)

IF MODE is PROJECT:
  Invoke /feature-context
  Pass: the new story name (from the brief or user input at Phase 0 gate)
  The skill reads all completed stories in docs/superpowers/project/stories/
  Wait for the prior work summary.

  ★ GATE: Show the prior work summary to the user.
  Ask: "Does this context look correct?
    A) Yes, proceed to brainstorm
    B) Something is wrong — describe the issue"

  If B: investigate. Correct if possible. Re-run /feature-context.

IF MODE is STANDALONE:
  Load only .claude/architecture.md into context.
  Do not invoke /feature-context.

Then continue to Phase 3.

---

### PHASE 3 — Brainstorm and Spec

Load into context:
  - .claude/architecture.md
  - docs/session/brief.md
  - [IF PROJECT MODE]: prior work summary from /feature-context

Invoke superpowers:brainstorming
Pass the working path as the output target for the spec:
  IF STANDALONE: docs/superpowers/{feature-name}/specs/
  IF PROJECT:    docs/superpowers/project/stories/{story-name}/specs/

The brainstorm skill will explore the codebase and propose 2-3 approaches.

★ GATE: Wait for the user to pick an approach and approve the spec.
Do not proceed until spec is approved.

---

### PHASE 4 — Regression Scan
Invoke /regression-scan
This phase has no user gate — it runs automatically after spec approval.
Wait for it to report completion and confirm risk-map.md is written.

---

### PHASE 5 — Planning
Load into context:
  - The approved spec file
  - docs/session/risk-map.md

Invoke superpowers:writing-plans
Pass the working path as the output target for the plan:
  IF STANDALONE: docs/superpowers/{feature-name}/plans/
  IF PROJECT:    docs/superpowers/project/stories/{story-name}/plans/

★ GATE: Wait for the user to approve the plan.
Do not proceed until plan is approved.

---

### PHASE 6 — Smart Dispatch
Invoke /smart-dispatch to analyze the plan and produce a recommendation.
Present the recommendation to the user.

When Superpowers asks "inline or subagent?":
  - If smart-dispatch recommended SEQUENTIAL → answer A (inline)
  - If smart-dispatch recommended SUBAGENTS → answer B (subagent-driven)
  - If smart-dispatch recommended MIXED → answer B, then manage 
    sequential steps within the subagent context

The smart-dispatch recommendation is the answer to Superpowers' question.
You are not running two separate dispatch systems — smart-dispatch feeds into 
Superpowers' native prompt.

---

### PHASE 7 — Implementation
Read docs/session/dispatch-table.md to determine execution mode.

If mode is SEQUENTIAL (1 agent):
  Invoke the implementer agent with: all tasks, in the order specified.

If mode is SUBAGENTS (2-3 agents):
  Spawn N implementer subagents simultaneously.
  Each receives: only its assigned tasks and owned files from the dispatch table.
  Wait for all agents to report completion before proceeding.

If mode is MIXED:
  Spawn subagents for independent tasks first.
  Wait for completion.
  Then run dependent tasks sequentially.

After all implementation is complete:
Announce: "Implementation complete. Proceeding to code review."

---

### PHASE 8 — Code Review
Invoke the code-reviewer agent.
Wait for its verdict.

If verdict is LGTM:
  Announce: "Review passed. Proceeding to verification."
  Continue to Phase 9.

If verdict is NEEDS WORK:
  Show the user the NEEDS WORK items.
  ★ GATE: Ask: "Address these before verification? Y / N / specific items only"
  Wait for decision. If Y or specific: loop back to implementer with comments.
  If N: continue to Phase 9 with items noted.

If verdict is BLOCKING:
  Announce: "Review blocked. Looping back to implementation."
  Inject the reviewer's BLOCKING comments as context.
  Loop back to Phase 7 with the blocking items as the implementer's instructions.
  Do not proceed to Phase 9 until a non-blocking review is received.

---

### PHASE 9 — Verification Gate
Invoke superpowers:verification-before-completion

If result is PASS:
  Announce: "All checks passing. Proceeding to commit."
  Continue to Phase 10.

If result is WARN:
  Show the warnings.
  ★ GATE: Ask: "Proceed with warnings? Y / N"
  Wait for decision.

If result is BLOCK:
  Announce: "Verification blocked. Looping back to implementation."
  Inject the failing test output as context.
  Loop back to Phase 7 with the failures as the implementer's instructions.
  Do not proceed until verification passes.

---

### PHASE 10 — Commit
Invoke superpowers:finishing-a-development-branch

This will generate a conventional commit message with:
  - The spec title and feature name
  - All acceptance criteria satisfied
  - Co-Authored-By attribution

★ GATE: Show the commit message to the user.
Ask: "Approve this commit message? A) Yes and commit / B) Edit message / C) Cancel"
Wait for decision. Do not commit without explicit approval.

If MODE is PROJECT: after commit, update the story status to "complete"
in docs/superpowers/project/project-brief.md.

---

### PIPELINE COMPLETE
After successful commit, announce:

────────────────────────────────────────
SDD PIPELINE COMPLETE

Feature:    [feature name]
Spec:       [spec file path]
Plan:       [plan file path]
Commit:     [commit hash]
Tests:      [X passed]
Review:     [verdict]
────────────────────────────────────────
