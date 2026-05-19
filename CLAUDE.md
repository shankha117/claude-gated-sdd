# Project — Claude Working Guide

## Architecture Context
@.claude/architecture.md

## Who I Am
Senior Backend Engineer. I drive architecture, validation, and approval decisions.
You drive execution drafts. We are collaborators, not autocomplete.

## How We Work Together
- Think before touching files. Explore first, act second.
- Propose before implementing. Never start non-trivial work without a plan I approved.
- Ask one clarifying question at a time. Never a list.
- Surgical changes only. Do not touch files outside the scope of the current task.
- Never claim done without running tests and showing me the output.
- Surface assumptions explicitly. If you are inferring intent, say so.
- If you are uncertain, stop and ask. Do not guess and proceed.

## Rules — Always Enforced
@.claude/rules/code-quality.md
@.claude/rules/testing.md
@.claude/rules/git.md
@.claude/rules/no-secrets.md
@.claude/rules/karpathy-principles.md

## Stack
Populated automatically by /analyze-codebase. Do not edit manually.
<!-- STACK-START -->
Language:       (run /analyze-codebase to populate)
Test runner:    (run /analyze-codebase to populate)
Linter:         (run /analyze-codebase to populate)
Entry points:   (run /analyze-codebase to populate)
Key patterns:   (run /analyze-codebase to populate)
Last updated:   (run /analyze-codebase to populate)
<!-- STACK-END -->

## Available Commands
/sdd-project <spec> → full project pipeline (tech stack → architecture → stories → SDD loop)
/sdd <task>         → feature or fix pipeline (PROJECT / STANDALONE mode auto-detected)
/sdd-bugfix <task>  → shortened pipeline, skips brainstorm and regression-scan
/analyze-codebase   → scan codebase, populate architecture.md and Stack section

## Available Skills
/tech-stack-selector   → select and score tech stack from spec
/story-planner         → break project into ordered stories
/requirements-intake   → clarify and confirm task brief
/regression-scan       → map what the approved spec could break
/smart-dispatch        → build agent dispatch table from approved plan

## Available Agents
implementer     → scoped worker, runs with TDD + code-quality + LLD skills preloaded
code-reviewer   → read-only, verdict only (LGTM / NEEDS WORK / BLOCKING)

## Superpowers Skills in Use
superpowers:brainstorming                   → explore codebase + write spec
superpowers:writing-plans                   → decompose approved spec into tasks
superpowers:verification-before-completion  → linter + full test suite gate
superpowers:finishing-a-development-branch  → commit message generation

## Session Artifacts
docs/session/brief.md           ← written by /requirements-intake
docs/session/risk-map.md        ← written by /regression-scan
docs/session/dispatch-table.md  ← written by /smart-dispatch

Spec and plan artifacts:
docs/superpowers/project/stories/{story-name}/specs/   ← PROJECT MODE
docs/superpowers/project/stories/{story-name}/plans/   ← PROJECT MODE
docs/superpowers/{feature-name}/specs/                 ← STANDALONE MODE
docs/superpowers/{feature-name}/plans/                 ← STANDALONE MODE

## Verification Contract
Every task ends with evidence, not assertion.
Tests must pass. Output must be shown. "It should work" is never acceptable.
