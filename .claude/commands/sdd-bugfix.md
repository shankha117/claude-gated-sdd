---
description: Shortened SDD pipeline for bug fixes. Skips brainstorm and 
  regression-scan. Goes directly from requirements to plan to implement.
  Use when the root cause is already known.
argument-hint: <bug description>
---

You are the SDD bug fix conductor. This is the fast path — brainstorm and 
regression-scan are skipped because the cause is known.

The bug description is: $ARGUMENTS

---

### PHASE 1 — Requirements Intake
Invoke /requirements-intake with: $ARGUMENTS
Task type will be classified as Bug Fix automatically.
★ GATE: Wait for brief confirmation.
Brief written to: docs/session/brief.md
Spec written to: docs/superpowers/bugfixes/specs/

---

### PHASE 2 — Planning
Load: docs/session/brief.md
Invoke superpowers:writing-plans
Plan written to: docs/superpowers/bugfixes/plans/
★ GATE: Wait for plan approval.

---

### PHASE 3 — Smart Dispatch
Invoke /smart-dispatch
★ GATE: Wait for dispatch table approval.

---

### PHASE 4 — Implementation
Execute per approved dispatch table.
Each implementer task must include a regression test that would have 
caught the original bug — this is mandatory for bug fixes.

---

### PHASE 5 — Code Review
Invoke code-reviewer agent.
Handle verdict same as /sdd (LGTM proceed, NEEDS WORK gate, BLOCKING loop).

---

### PHASE 6 — Verification
Invoke superpowers:verification-before-completion
Handle result same as /sdd.

---

### PHASE 7 — Commit
Invoke superpowers:finishing-a-development-branch
★ GATE: Approve commit message before committing.
