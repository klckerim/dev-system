---
name: new-project
description: Scaffold a new project in ~/src from the dev-system template (AGENTS.md, CLAUDE.md, docs/, scripts/verify.sh, CI, .claude/) and enable the right stack packs.
argument-hint: "[project-name]"
disable-model-invocation: true
---

Create a new project named `$ARGUMENTS` (ask for a kebab-case name if empty).

Template: `~/.config/dev-system/templates/project/` (symlink to `~/src/dev-system/templates/project/`).

## 1. Ask (one AskUserQuestion call)
- **Stack** (multi-select): .NET backend · Web frontend (React + TypeScript + Vite) · iOS · Other (describe)
- **Database** (if .NET backend): PostgreSQL (default) · SQL Server · None
- **One-line purpose**: what real problem it solves and for whom
- **Location**: default `~/src/<name>`

If the target folder exists and is not empty, stop and ask.

## 2. Copy the template
```bash
mkdir -p <dir> && cp -R ~/.config/dev-system/templates/project/. <dir>/ \
  && mv <dir>/_claude <dir>/.claude && mv <dir>/_github <dir>/.github
```
(The template stores `.claude/` and `.github/` as `_claude/` and `_github/`; the `mv` restores the real names.)

## 3. Scaffold the stack with official tooling (don't hand-write project files)
- **.NET backend**: `dotnet new sln -n <Name>`, `dotnet new webapi -o src/<Name>.Api`, `dotnet new xunit -o tests/<Name>.Api.Tests`, add both to the solution, add the project reference, `dotnet new gitignore`. Create `.csharpierrc.json` with `{ "printWidth": 120 }` (the dotnet-pack format hook only runs when this file exists).
  - Database: add `compose.yaml` at the root with the chosen database (named volume, healthcheck, credentials from `.env` with a committed `.env.example`). PostgreSQL: `postgres:17`. SQL Server: `mcr.microsoft.com/mssql/server:2022-latest` with `platform: linux/amd64` (runs via Rosetta on Apple Silicon).
- **Web frontend**: `npm create vite@latest web -- --template react-ts`, then in `web/`: `npm install`, `npm install -D prettier`, add `.prettierrc` with `{}`, and add `"typecheck": "tsc -b"` to `package.json` scripts (keep the existing `lint`, `build`). Add Vitest + Testing Library when the first component test is written, with a `"test": "vitest run"` script.
- **iOS**: don't scaffold. Tell me the Xcode project must be created in Xcode first; an ios-pack and the official `swift-lsp` plugin come later.
- Merge stack `.gitignore` entries into the template's `.gitignore`.

## 4. Prune what the stack doesn't use
- `.github/dependabot.yml`: keep `github-actions`; keep `nuget` only for .NET; keep `npm` only for web and point its `directory` at the folder that holds `package.json`.
- `.worktreeinclude`: keep only paths that exist in this layout.
- `scripts/verify.sh` auto-detects the stack. Only add project-specific checks in its last section.

## 5. Fill in AGENTS.md and prove the commands
Replace every `<...>` placeholder: name, purpose, stack, structure, and the exact Build / Test / Lint / Run commands. Then run `bash scripts/verify.sh full` and make it pass. Fix the table if a command was wrong.

## 6. Enable stack packs (project scope)
Run from `<dir>`, only for the chosen stacks:
```bash
claude plugin install dotnet-pack@kerim-dev --scope project
claude plugin install web-pack@kerim-dev --scope project
```
If the command fails, add `"enabledPlugins": { "dotnet-pack@kerim-dev": true }` (and/or `web-pack@kerim-dev`) to `<dir>/.claude/settings.json` instead.

## 7. Git
`git init -b main`, `git add -A`, `git commit -m "chore: scaffold project"`.
Ask whether to create a private GitHub repo (`gh repo create <name> --private --source . --push`). Don't create it without a yes. After pushing, CI runs `scripts/verify.sh full` on every PR.

## 8. Finish
Report in Turkish: what was created, the verified commands, and the next step: open the folder in VS Code, start `claude` there, and run `/spec` for the first feature.
