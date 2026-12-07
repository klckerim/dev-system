---
name: activity
description: Report which agents ran in this project, how long they took, how many tokens they used, and how verification went.
argument-hint: "[--days N | --all | project-name]"
disable-model-invocation: true
allowed-tools: Bash(bash ~/.config/dev-system/bin/activity.sh *)
---

## Activity log
!`bash ~/.config/dev-system/bin/activity.sh $ARGUMENTS`

Summarize the report above for me in Turkish, in at most 8 lines:
- Which agents did the most work and which used the most tokens.
- Anything unusual: a subagent much more expensive than its job warrants, very long runs, repeated verify failures.
- One concrete suggestion if there is a real one (e.g. move a simple agent to `model: haiku`, `/clear` more often). Otherwise say nothing.

Token numbers are estimates from local transcripts. For the authoritative share of plan limits, point me to `/usage`.
