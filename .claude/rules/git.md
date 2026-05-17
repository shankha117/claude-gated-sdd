# Git Rules
Always active.

## Commit Format
Use conventional commits strictly:
  feat: description       → new feature
  fix: description        → bug fix
  refactor: description   → restructuring without behavior change
  test: description       → test additions or changes
  chore: description      → tooling, deps, config

## Commit Body
Every commit must include a body that references:
- The spec or brief it implements (file path or feature name)
- The acceptance criteria it satisfies
- Co-Authored-By: Claude (claude@anthropic.com)

## Branch Naming
- Features: feat/<short-description>
- Bug fixes: fix/<short-description>
- Never commit directly to main or master.

## Commit Discipline
- One logical change per commit.
- Never commit broken tests.
- Never commit with linter errors.
- Stage only the files relevant to the current task. Review git diff before staging.
