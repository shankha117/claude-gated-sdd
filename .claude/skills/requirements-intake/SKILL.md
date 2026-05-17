---
name: requirements-intake
description: First phase of the SDD pipeline. Takes the user's raw task description 
  and produces a structured requirements brief through clarifying questions. 
  Writes docs/session/brief.md. Invoked automatically by /sdd.
---

# Requirements Intake Protocol

## Phase 1 — Read and Classify
Read the task description provided.
Silently classify it as one of:
  - Feature: new capability or behavior
  - Bug fix: incorrect existing behavior  
  - Refactor: restructuring without behavior change
  - Enhancement: improvement to existing capability

Announce the classification and your reasoning in one sentence before continuing.

## Phase 2 — Load Context
Read .claude/architecture.md to understand the codebase.
Identify which modules the task likely touches based on the description.
Do not ask the user about things you can infer from the architecture snapshot.

## Phase 3 — Clarifying Questions
Ask clarifying questions ONE AT A TIME. Wait for the answer before asking the next.
Stop asking when you have enough to write an unambiguous brief.
Maximum 4 questions. If you need more than 4, the task is too large — flag this.

For each question, provide 2-3 suggested answers the user can pick from, plus 
a free-text option. Format like this:

────────────────────────────────────────
QUESTION 1 of [estimated total]

[Your question here]

Suggestions:
  A) [option]
  B) [option]  
  C) [option]
  D) Other — tell me

────────────────────────────────────────

Also proactively suggest improvements to scope if you see them:
"I notice X — would you also like to Y? It would take minimal extra effort 
and prevent Z problem later."

## Phase 4 — Write Brief
Write docs/session/brief.md with this exact structure:

```markdown
# Requirements Brief
Date: [YYYY-MM-DD]
Type: [Feature / Bug fix / Refactor / Enhancement]
Task: [original user description]

## Problem Statement
[What problem does this solve, in one clear paragraph]

## Acceptance Criteria
- [ ] [specific, testable criterion]
- [ ] [specific, testable criterion]
- [ ] [specific, testable criterion]

## Scope
In scope:
- [explicit list]

Out of scope:
- [explicit list — prevents scope creep]

## Affected Modules
[file or module path] — [why it's affected]

## Constraints and Notes
[anything that constrains the implementation]
```

## Phase 5 — Present and Gate
Show the brief to the user.
End with:

────────────────────────────────────────
REQUIREMENTS BRIEF READY

Does this brief correctly capture what you want to build?
  A) Yes, proceed to brainstorm
  B) Edit [specific section]
  C) Start over

────────────────────────────────────────

Do not proceed to the next pipeline phase until the user confirms A.
