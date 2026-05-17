# Code Quality Rules
Always active.

## General
- No dead code. Do not leave commented-out blocks.
- No magic numbers or strings. Use named constants.
- Functions do one thing. If you need "and" to describe it, split it.
- Cyclomatic complexity must stay low. Prefer early returns over deep nesting.

## Python Specific
- Follow PEP8 as the baseline. Enforce with Ruff or Flake8 (E/W rules); stricter is better.
- Black formatter must pass with zero changes before any commit.
- Pylint score must be 10.00/10 before any commit.
- Pydocstyle must pass. Every public function and class needs a docstring.
- Type hints required on all function signatures.
- No bare except clauses. Always catch specific exceptions.
- Every line of logic must have a comment explaining what it does and why.
  Use an inline comment or a single line above. No uncommented logic.


## Universal
- Run the linter before claiming implementation is complete.
- Show linter output as evidence. Do not assert it passes without running it.
