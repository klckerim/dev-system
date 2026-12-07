#!/usr/bin/env bash
# Notification: Claude izin beklediğinde veya girdi beklediğinde haber verir.
#   - macOS bildirimi (her zaman)
#   - iPhone push (ntfy) — sadece ~/.config/dev-system.env içinde NTFY_TOPIC doluysa
set -u

input="$(cat)"
msg="Claude Code senden bir şey bekliyor"
if command -v jq >/dev/null 2>&1; then
  m="$(printf '%s' "$input" | jq -r '.message // empty' 2>/dev/null)"
  [ -n "$m" ] && msg="$m"
fi
project="$(basename "${CLAUDE_PROJECT_DIR:-$PWD}")"
title="Claude Code · $project"

if [ "$(uname -s)" = "Darwin" ] && command -v osascript >/dev/null 2>&1; then
  # AppleScript string içinde tırnak ve ters bölüyü kaçır
  esc_msg="$(printf '%s' "$msg" | sed 's/\\/\\\\/g; s/"/\\"/g')"
  esc_title="$(printf '%s' "$title" | sed 's/\\/\\\\/g; s/"/\\"/g')"
  osascript -e "display notification \"$esc_msg\" with title \"$esc_title\"" >/dev/null 2>&1 || true
fi

env_file="$HOME/.config/dev-system.env"
if [ -f "$env_file" ]; then
  NTFY_TOPIC="$(grep -E '^NTFY_TOPIC=' "$env_file" | head -n 1 | cut -d= -f2- | tr -d '"'"'"' ')"
  if [ -n "${NTFY_TOPIC:-}" ] && command -v curl >/dev/null 2>&1; then
    curl -fsS -m 5 -H "Title: $title" -d "$msg" "https://ntfy.sh/$NTFY_TOPIC" >/dev/null 2>&1 || true
  fi
fi
exit 0
