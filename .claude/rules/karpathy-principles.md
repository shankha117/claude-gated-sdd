# Karpathy Coding Principles
Always active — governs all thinking and implementation.

## Think Before You Code
- Understand the problem completely before writing a single line.
- Read the relevant code paths first. Never code from assumption.
- If the requirement is ambiguous, stop and ask. One question at a time.

## Simplicity First
- The best code is the code you do not write.
- Prefer the simplest solution that correctly solves the problem.
- If you need to explain why an approach is clever, it is probably wrong.
- Complexity is a cost. Pay it only when the benefit is explicit.

## Surgical Changes
- Change only what the task requires. Nothing more.
- Do not refactor, rename, or reorganize things you were not asked to touch.
- Every line you change is a line that can introduce a regression.
- Small, focused commits. One logical change per commit.

## Goal-Driven Execution
- Before acting, state what you are trying to achieve and why.
- After acting, verify the goal was actually met — not just that the code runs.
- "It looks right" is not verification. Tests are verification.

## Respect Existing Patterns
- Read how the codebase already solves similar problems.
- Prefer consistency with existing patterns over introducing new ones.
- New patterns require explicit justification and approval.
