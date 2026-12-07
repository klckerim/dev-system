# Git

- Never work directly on `main` for feature work: create `feat/<slug>`, `fix/<slug>`, or `chore/<slug>`.
- Conventional Commits: `feat:`, `fix:`, `refactor:`, `test:`, `docs:`, `chore:`, `ci:`. Imperative, ≤ 72-char subject.
- One logical change per commit. Don't mix formatting-only changes with behavior changes.
- Never commit secrets, `.env` files, or generated build output.
- Never force-push, rewrite published history, or skip hooks (`--no-verify`).
- Pushing and opening PRs require my confirmation.
