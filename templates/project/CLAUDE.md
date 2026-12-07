@AGENTS.md

## Claude Code
- Specs: `docs/specs/` · Decisions: `docs/adr/` · Progress: `docs/PROGRESS.md` (loaded at session start)
- Pass/fail check: `bash scripts/verify.sh fast|full` (a Stop hook runs `fast` after you edit code; CI runs `full`).
- Start a feature with `/spec`, finish it with `/pr`, end the session with `/handoff`.
- Path-specific rules for this project go in `.claude/rules/` (use `paths:` frontmatter to scope them).
