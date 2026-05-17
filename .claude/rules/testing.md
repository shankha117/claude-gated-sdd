# Testing Rules
Always active.

## TDD Contract
- Write the failing test first. Run it. Confirm it fails for the right reason.
- Then write the minimum implementation to make it pass.
- Then run the test again. Confirm it passes.
- Never write implementation code without a corresponding test.

## Coverage
- Every new function must have at least one unit test.
- Every bug fix must have a regression test that would have caught the original bug.
- Happy path + at least one edge case + at least one failure case per feature.

## Test Quality
- Tests must test behavior, not implementation details.
- A test that passes when the code is wrong is worse than no test.
- Use fixtures and factories over raw test data literals.
- Tests must be independent. No test should depend on another test's side effects.

## Running Tests
- Run the full test suite after every implementation step.
- Show the full output — pass count, fail count, skip count.
- Never truncate or summarize test output when there are failures.
- A skipped test is not a passing test. Explain any skips.
