# Testing

- New behavior gets tests; bug fixes get a test that fails before the fix.
- Test behavior through public interfaces, not implementation details.
- Never delete, skip, or weaken a failing test to make the suite pass. If a test is wrong, explain why and ask.
- Prefer integration tests with real dependencies (Testcontainers, in-memory hosts) over heavy mocking for data access.
- Report test results honestly: counts, failures, and anything not run.
