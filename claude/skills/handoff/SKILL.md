---
name: handoff
description: Update docs/PROGRESS.md at the end of a work session so the next session (or another agent) can continue without chat history.
disable-model-invocation: true
---

Update `docs/PROGRESS.md` so a fresh session can pick up the work. It is loaded automatically at session start, so keep it **under 80 lines**.

Context for this session:
- Branch and status: !`git branch --show-current 2>/dev/null || echo '(not a git repo)'; git status --short 2>/dev/null | head -20`
- Recent commits: !`git log --oneline -10 2>/dev/null || true`

Steps:
1. Read the current `docs/PROGRESS.md` (create it from the template structure if missing).
2. Update the sections:
   - **Now**: current goal, active spec link, branch, one-line status.
   - **Next**: the next 3–5 concrete steps, in order. Most important section.
   - **Done (recent)**: what this session completed; keep only the last ~10 items, drop older ones.
   - **Open questions / blockers**: unresolved items that need me.
   - **Decisions**: links to ADRs (don't duplicate ADR content).
3. Remove stale content instead of appending forever.
4. Don't commit. Show me the diff summary in Turkish.
