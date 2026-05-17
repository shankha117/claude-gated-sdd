---
name: regression-scan
description: Reads the approved spec and maps which existing modules, tests, and 
  contracts the proposed changes could break. Produces a risk map injected into 
  superpowers:writing-plans. Runs automatically after spec approval in /sdd. 
  No user gate — feeds silently into plan phase.
---

# Regression Scan Protocol

## Phase 1 — Load Inputs
Read docs/session/brief.md for the accepted requirements.
Read the approved spec from docs/superpowers/{feature-name}/specs/ 
  (most recently written spec file).
Read .claude/architecture.md for the module map.

## Phase 2 — Identify Touch Points
For every module or file the spec says will be changed:
  1. Find all other files that import or call it (grep for imports and usages)
  2. Find all existing tests that cover it (grep in test directories)
  3. Find all API contracts it exposes (routes, function signatures, schemas)
  4. Find all database models or migrations it touches

## Phase 3 — Assess Risk
Classify each touch point:

HIGH RISK: touched by multiple callers OR has existing tests that could 
  break OR exposes a contract external code depends on.

MEDIUM RISK: touched by one other module OR has partial test coverage.

LOW RISK: internal utility, well-isolated, already well-tested.

## Phase 4 — Produce Risk Map
Write docs/session/risk-map.md:

```markdown
# Regression Risk Map
Generated: [timestamp]
Spec: [spec file name]

## High Risk Touch Points
- [file path]: [why high risk] → [what to watch out for]

## Medium Risk Touch Points  
- [file path]: [why medium risk] → [what to watch out for]

## Contracts That Must Not Break
- [contract description]: [who depends on it]

## Suggested Extra Test Coverage
- [specific test to add]: [what regression it prevents]

## Safe to Change
- [file path]: [why it's isolated]
```

## Phase 5 — Silent Handoff
Do not present a gate to the user.
Tell the user: "Regression scan complete. Risk map written to 
  docs/session/risk-map.md. Proceeding to planning."
Then immediately continue the pipeline to superpowers:writing-plans.
Inject the risk map content as context when invoking the plan skill.
