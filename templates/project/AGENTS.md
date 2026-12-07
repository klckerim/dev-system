# <Project Name>

<One paragraph: what real problem this solves, for whom, and what "done" looks like for v1.>

## Stack
- <e.g. .NET 10 Web API, EF Core + PostgreSQL, React + TypeScript (Vite)>

## Commands
Run from the repo root unless noted. Keep these exact and working; agents rely on them.

| Task | Command |
| --- | --- |
| **Verify (fast / full)** | `bash scripts/verify.sh fast` · `bash scripts/verify.sh full` |
| Build | `<command>` |
| Test | `<command>` |
| Lint / format | `<command>` |
| Run locally | `<command>` |

## Structure
```
<top-level folders and what lives where>
```

## Architecture
- <key boundaries, data flow, external services. Link ADRs: docs/adr/>

## Conventions
- <only project-specific rules that differ from or add to the defaults>

## Definition of Done
- `bash scripts/verify.sh full` passes (the same check CI runs); no new warnings.
- New behavior has tests; bug fixes have a regression test.
- Acceptance criteria in the spec are met.
- Significant decisions recorded as ADRs; `docs/PROGRESS.md` updated.
