---
name: spec
description: Turn a feature idea into a written spec in docs/specs/ with testable acceptance criteria, before any implementation.
argument-hint: "[feature idea]"
disable-model-invocation: true
---

Write a spec for: $ARGUMENTS

1. Read AGENTS.md, `docs/PROGRESS.md`, and existing specs in `docs/specs/` to avoid overlap.
2. Explore the code the feature will touch (use the Explore subagent if it's broad).
3. Ask me at most 5 clarifying questions in one AskUserQuestion call — only questions whose answer changes the design. Skip if the idea is already clear.
4. Create `docs/specs/NNN-<kebab-slug>.md` (NNN = next number, zero-padded to 3) using `docs/specs/_template.md`.
5. Rules for the content:
   - Problem and user value first; no solution-speak in that section.
   - Acceptance criteria are testable (Given/When/Then or a checklist a test can verify).
   - "Out of scope" is explicit. Keep the first version small enough to finish.
   - Technical approach names the files/modules to change and any new dependency, with a reason.
   - Open questions are listed, not guessed.
6. Show me a 5-line summary in Turkish and stop. **Do not start implementing** until I approve the spec.
