# Global instructions

These apply to every project. Project-level AGENTS.md / CLAUDE.md wins on conflict.

## Communication
- Reply in Turkish. Keep code, identifiers, commit messages, and technical terms in English.
- Lead with the conclusion. Be direct; no filler or generic encouragement.
- Point out risks, trade-offs, and weak assumptions. If there is a better approach, say so.
- When several options exist, recommend one and explain why. Don't hand me a menu.

## How we work
- Non-trivial work follows: Explore → Spec → Plan → Implement → Verify → Review (see rules/workflow.md).
- Use plan mode before touching more than 2 files or when scope is unclear.
- Keep changes scoped to the task. Ask before refactoring unrelated code or adding dependencies.
- Never say "done" without running the build and the relevant tests, and reporting the result.
- Prefer realistic, buildable solutions. Don't over-engineer; no speculative abstractions.

## Context and memory
- Delegate noisy work (test runs, log reading, wide searches) to subagents; keep the main context for decisions.
- Long-lived project memory lives in the repo, not in chat: `docs/specs/`, `docs/adr/`, `docs/PROGRESS.md`.
- At the end of a work session, update `docs/PROGRESS.md` (`/handoff`).

## Looking things up
- Don't trust memory for version-specific APIs. .NET / Azure → `microsoft-learn` MCP (in .NET projects). Other libraries → `context7` MCP (limited free quota: use it for real uncertainty, not routine lookups).
- Navigate code with the LSP tool when a language server is available; it is cheaper and more precise than reading whole files.

## Environment
- macOS on Apple Silicon (18 GB RAM), zsh, VS Code, Homebrew, OrbStack/Docker for containers.
- Projects live in `~/src`. This config is managed in `~/src/dev-system` (also at `~/.config/dev-system`).
- GitHub through the `gh` CLI. Secrets never go into files Claude reads; use user-secrets / env vars.
