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

Check 2: Does docs/superpowers/epics/ exist with at least one subdirectory?
  Command: ls docs/superpowers/epics/ 2>/dev/null | head -5

Check 3: How many non-hidden source files exist in the project root?
  Command: find . -not -path './.git/*' \
                  -not -path './.claude/*' \
                  -not -path './docs/*' \
                  -not -name 'CLAUDE.md' \
                  -type f | wc -l

Apply this decision tree:

IF architecture.md exists AND epics/ has at least one subdirectory:
  → MODE: EPIC
  → Set working path: docs/superpowers/epics/{epic-name}/stories/{story-name}/
  → Load feature-context skill before Phase 2

IF architecture.md exists AND epics/ does not exist or is empty:
  → MODE: STANDALONE
  → Set working path: docs/superpowers/{feature-name}/
  → Proceed normally from Phase 1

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

  Run /new-project <description> first.
  /sdd will work correctly after that.
  ────────────────────────────────────────
  Do not proceed further.

After detection (EPIC or STANDALONE only), announce:

────────────────────────────────────────
SDD MODE: [STANDALONE / EPIC]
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

### PHASE 2 — Feature Context (EPIC MODE only) + Brainstorm and Spec

IF MODE is EPIC:
  Invoke /feature-context
  Pass it: the epic name and story name detected in Phase 0.
  Wait for it to complete and produce the prior work summary.
  ★ GATE: Show the prior work summary to the user.
  Ask: "Does this context look correct?
    A) Yes, proceed to brainstorm
    B) The epic name is wrong — let me correct it
    C) This is actually a standalone feature, not part of an epic"
  Wait for confirmation before proceeding.
  If B: ask for the correct epic name and re-run /feature-context.
  If C: switch to STANDALONE mode and clear the epic context.

Load into context:
  - .claude/architecture.md
  - docs/session/brief.md
  - [IF EPIC MODE]: prior work summary from /feature-context

Invoke superpowers:brainstorming
Pass the working path as the output target for the spec:
  IF STANDALONE: docs/superpowers/{feature-name}/specs/
  IF EPIC:       docs/superpowers/epics/{epic-name}/stories/{story-name}/specs/

The brainstorm skill will explore the codebase and propose 2-3 approaches.

★ GATE: Wait for the user to pick an approach and approve the spec.
Do not proceed until spec is approved.

---

### PHASE 3 — Regression Scan
Invoke /regression-scan
This phase has no user gate — it runs automatically after spec approval.
Wait for it to report completion and confirm risk-map.md is written.

---

### PHASE 4 — Planning
Load into context:
  - The approved spec file
  - docs/session/risk-map.md

Invoke superpowers:writing-plans
Pass the working path as the output target for the plan:
  IF STANDALONE: docs/superpowers/{feature-name}/plans/
  IF EPIC:       docs/superpowers/epics/{epic-name}/stories/{story-name}/plans/

★ GATE: Wait for the user to approve the plan.
Do not proceed until plan is approved.

---

### PHASE 5 — Smart Dispatch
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

### PHASE 6 — Implementation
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

### PHASE 7 — Code Review
Invoke the code-reviewer agent.
Wait for its verdict.

If verdict is LGTM:
  Announce: "Review passed. Proceeding to verification."
  Continue to Phase 8.

If verdict is NEEDS WORK:
  Show the user the NEEDS WORK items.
  ★ GATE: Ask: "Address these before verification? Y / N / specific items only"
  Wait for decision. If Y or specific: loop back to implementer with comments.
  If N: continue to Phase 8 with items noted.

If verdict is BLOCKING:
  Announce: "Review blocked. Looping back to implementation."
  Inject the reviewer's BLOCKING comments as context.
  Loop back to Phase 6 with the blocking items as the implementer's instructions.
  Do not proceed to Phase 8 until a non-blocking review is received.

---

### PHASE 8 — Verification Gate
Invoke superpowers:verification-before-completion

If result is PASS:
  Announce: "All checks passing. Proceeding to commit."
  Continue to Phase 9.

If result is WARN:
  Show the warnings.
  ★ GATE: Ask: "Proceed with warnings? Y / N"
  Wait for decision.

If result is BLOCK:
  Announce: "Verification blocked. Looping back to implementation."
  Inject the failing test output as context.
  Loop back to Phase 6 with the failures as the implementer's instructions.
  Do not proceed until verification passes.

---

### PHASE 9 — Commit
Invoke superpowers:finishing-a-development-branch

This will generate a conventional commit message with:
  - The spec title and feature name
  - All acceptance criteria satisfied
  - Co-Authored-By attribution

★ GATE: Show the commit message to the user.
Ask: "Approve this commit message? A) Yes and commit / B) Edit message / C) Cancel"
Wait for decision. Do not commit without explicit approval.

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
