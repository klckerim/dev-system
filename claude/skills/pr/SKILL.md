---
name: pr
description: Prepare the current work for a pull request — verify, review in parallel, commit with Conventional Commits, push, and open a PR with gh.
argument-hint: "[optional PR title]"
disable-model-invocation: true
---

Prepare the current changes for a pull request. $ARGUMENTS

Current state:
- Branch: !`git branch --show-current 2>/dev/null || echo '(not a git repo)'`
- Changes: !`git status --short 2>/dev/null | head -30`

## Steps
1. **Branch**: if on `main`/`master`, create a branch (`feat/…`, `fix/…`, `chore/…`) named after the change before anything else.
2. **Verify**: delegate to the `test-runner` subagent (it runs `scripts/verify.sh full`, the same check CI runs). If anything fails, stop and fix (or report) before continuing.
3. **Review in parallel**: launch `code-reviewer` and, if auth, input handling, data access, or dependencies changed, `security-reviewer` at the same time. Give each the branch name, what the change is meant to do, and the spec path if there is one.
4. **Triage**: fix BLOCKER/CRITICAL/HIGH findings (re-run tests after). List MAJOR/MEDIUM ones for me with your recommendation; don't silently ignore them.
5. **Commit**: group into logical Conventional Commits. Never commit secrets or unrelated files.
6. **Push and PR** (I'll be asked to confirm): `git push -u origin <branch>`, then `gh pr create` with:
   - Title: Conventional Commit style
   - Body: **What / Why**, **How** (key decisions, link the spec/ADR), **Testing** (what ran, results), **Notes** (risks, follow-ups)
   If there is no `origin` remote, stop after committing and tell me.
7. Run `/handoff` to update `docs/PROGRESS.md`.

Report in Turkish: PR URL, test result, review findings that remain open.
