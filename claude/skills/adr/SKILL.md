---
name: adr
description: Record an architecture decision (ADR) in docs/adr/. Use when choosing between technologies, patterns, or designs with lasting consequences (database, auth approach, messaging, project structure, major library).
argument-hint: "[decision title]"
---

Record an architecture decision: $ARGUMENTS

1. List `docs/adr/` to find the next number (NNNN, zero-padded to 4) and any related or superseded ADRs.
2. Create `docs/adr/NNNN-<kebab-slug>.md` from `docs/adr/0000-template.md`.
3. Content rules:
   - **Context**: the forces and constraints (scale, team size, deadline, cost, existing stack). Facts, not opinions.
   - **Options**: 2–3 realistic options, each with concrete pros and cons. No straw men.
   - **Decision**: the chosen option and the deciding reason in 1–3 sentences.
   - **Consequences**: what gets easier, what gets harder, and what would make us revisit this.
   - Under one page. Status `Proposed` until I approve, then `Accepted`.
4. If this supersedes an ADR, set the old one's status to `Superseded by NNNN`.
5. Add a one-line link under "Decisions" in `docs/PROGRESS.md`.
