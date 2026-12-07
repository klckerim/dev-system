#!/usr/bin/env bash
# SessionStart: git durumu + docs/PROGRESS.md'yi ("nerede kaldık") bağlama ekler.
# SessionStart hook'unun stdout'u Claude'un bağlamına eklenir. /clear ve compact sonrası da çalışır.
set -u
input="$(cat)"

cwd=""
command -v jq >/dev/null 2>&1 && cwd="$(printf '%s' "$input" | jq -r '.cwd // empty' 2>/dev/null)"
[ -z "$cwd" ] && cwd="${CLAUDE_PROJECT_DIR:-$PWD}"
root="$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null || true)"

if [ -n "$root" ]; then
  branch="$(git -C "$root" branch --show-current 2>/dev/null)"
  changed="$(git -C "$root" status --porcelain 2>/dev/null | wc -l | tr -d ' ')"
  echo "Git: branch '${branch:-detached}', $changed uncommitted file(s)."
else
  root="$cwd"
fi

progress="$root/docs/PROGRESS.md"
[ -f "$progress" ] || exit 0

echo
echo "## Project progress (from docs/PROGRESS.md — first 80 lines)"
head -n 80 "$progress"
lines="$(wc -l < "$progress" | tr -d ' ')"
if [ "$lines" -gt 80 ]; then
  echo
  echo "(PROGRESS.md has $lines lines; read the full file if needed and consider trimming it.)"
fi
exit 0
