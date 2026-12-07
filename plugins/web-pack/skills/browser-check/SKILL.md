---
name: browser-check
description: Verify a web UI change in a real browser with Playwright CLI (open the page, interact, take screenshots, read console errors). Use after changing UI, routing, forms, or styles, and when debugging a bug that only shows in the browser.
argument-hint: "[url or flow to check]"
---

Verify in a real browser: $ARGUMENTS

Use `playwright-cli` (token-efficient browser automation for coding agents). If it is missing, tell me to run `npm install -g @playwright/cli@latest` — don't install it yourself.

1. Make sure the dev server is running (see "Run locally" in AGENTS.md). Start it in the background if needed and note the URL.
2. Run `playwright-cli --help` once to see the available commands.
3. Use a session named after the project so state is isolated: `-s <project-name>`.
4. Open the page, then walk the flow the change affects: navigate, fill forms, click, wait for the result. Prefer `snapshot` (with `--depth` to keep it small) and `find` over full-page dumps.
5. Capture evidence: one `screenshot --filename=...` per relevant state (success and failure paths), saved under a temporary folder outside `src/`. Check the console and network output for errors.
6. Close the session when done.

Report: steps taken, what worked, what didn't (with console errors), and screenshot paths. If behavior is wrong, fix it and re-check before reporting done.
