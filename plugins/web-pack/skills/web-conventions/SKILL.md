---
name: web-conventions
description: TypeScript / React / frontend conventions. Use when writing, changing, or reviewing .ts, .tsx, .js, .jsx, or CSS files, or frontend tests.
paths: "**/*.ts, **/*.tsx, **/*.js, **/*.jsx, **/*.css, **/package.json"
---

# Web conventions

Project choices in AGENTS.md override these defaults. Follow existing patterns first.

## TypeScript
- `strict: true`. No `any`; use `unknown` and narrow. No non-null assertions (`!`) without a comment explaining why it's safe.
- Validate data at the boundary (API responses, forms, env) with zod; derive types from schemas.
- Named exports. Keep modules small and feature-oriented (`features/<name>/…`).

## React
- Function components and hooks only. Keep components presentational; move data fetching and logic into hooks.
- Server state with TanStack Query (caching, retries, invalidation); don't hand-roll fetch + useEffect for it.
- Local UI state with `useState`/`useReducer`; add a global store only when prop drilling becomes real pain.
- Every async UI has loading, empty, and error states.
- Accessibility: semantic elements, labels for inputs, keyboard navigation, visible focus.

## API calls
- One typed API client module; base URL from env (`import.meta.env.VITE_API_URL`). Never put secrets in frontend env vars — they ship to the browser.
- Handle non-2xx responses explicitly; surface `ProblemDetails` messages from .NET APIs.

## Tooling
- Respect the existing lockfile and package manager (npm/pnpm). Don't switch managers.
- ESLint + Prettier; the format hook runs the project's Prettier after edits.

## Testing
- Unit/component: Vitest + Testing Library (test behavior from the user's view, query by role/label).
- E2E: Playwright Test (`@playwright/test`) for critical flows, run in CI.
- After UI changes, verify in a real browser with the `browser-check` skill (Playwright CLI) and report screenshots as evidence.
- `package.json` has `typecheck` (`tsc -b` or `tsc --noEmit`), `lint`, `test`, and `build` scripts; `scripts/verify.sh` calls them.
