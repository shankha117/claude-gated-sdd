# Code Quality Rules
Always active.

## General
- No dead code. Do not leave commented-out blocks.
- No magic numbers or strings. Use named constants.
- Functions do one thing. If you need "and" to describe it, split it.
- Cyclomatic complexity must stay low. Prefer early returns over deep nesting.

## Python Specific
- Black formatter must pass with zero changes before any commit.
- Pylint score must be 10.00/10 before any commit.
- Pydocstyle must pass. Every public function and class needs a docstring.
- Type hints required on all function signatures.
- No bare except clauses. Always catch specific exceptions.

## JavaScript / TypeScript Specific
- ESLint must pass with zero errors before any commit.
- No any types in TypeScript without explicit justification.
- Prefer const over let. Never use var.

## Universal
- Run the linter before claiming implementation is complete.
- Show linter output as evidence. Do not assert it passes without running it.
