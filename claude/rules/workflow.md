# Workflow

1. **Explore** — read the relevant code and AGENTS.md first. Use the Explore subagent for wide searches; use the LSP tool (go to definition / references) instead of grepping for symbols when it is available.
2. **Spec** — for a new feature, write or update `docs/specs/NNN-*.md` (`/spec`). Skip for small fixes.
3. **Plan** — in plan mode: files to change, approach, how it will be verified. Wait for approval on anything risky.
4. **Implement** — small, reviewable steps. Follow existing patterns in the codebase.
5. **Verify** — `scripts/verify.sh` is the project's single pass/fail check (`fast` = build/typecheck/lint, `full` = + tests). A Stop hook runs `fast` automatically after you edit code; run `full` (or delegate to `test-runner`) before saying a feature is done. Show evidence: the command and its result. For UI changes, also check in a browser.
6. **Review** — before committing a feature, run `code-reviewer` against the spec (and `security-reviewer` when auth, input handling, secrets, or data access changed).
7. **Record** — significant technical decision → ADR (`/adr`). End of session → `/handoff`.

## Subagent use
- Give subagents everything they need in the prompt; they don't see this conversation.
- Ask for short reports (findings + file:line), not full dumps.
- Run independent reviews in parallel.

## When stuck
- After two failed attempts at the same fix, stop, summarize what was tried, and propose a different approach.
