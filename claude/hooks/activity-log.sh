#!/usr/bin/env bash
# Proje bazında aktivite kaydı (bağlam maliyeti sıfır; Claude bu dosyayı görmez).
#
#   activity-log.sh agent     SubagentStop: hangi agent, ne kadar sürdü, kaç token, kaç tool çağrısı, son mesajın özeti
#   activity-log.sh session   SessionEnd:   ana oturumun toplamları (subagent'lar hariç)
#
# Kayıt: ~/.local/share/dev-system/activity/<proje>.jsonl  (Claude Code'un 30 günlük temizliğinden etkilenmez)
# Görüntüleme: /activity  veya  bash ~/src/dev-system/bin/activity.sh
# Token sayıları transcript'ten hesaplanan tahmindir; plan limiti için /usage esas alınır.
set -u

input="$(cat)"
command -v jq >/dev/null 2>&1 || exit 0
kind="${1:-agent}"
dir="${DEV_SYSTEM_ACTIVITY_DIR:-$HOME/.local/share/dev-system/activity}"

cwd="$(printf '%s' "$input" | jq -r '.cwd // empty')"
[ -z "$cwd" ] && cwd="${CLAUDE_PROJECT_DIR:-$PWD}"
root="$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null || printf '%s' "$cwd")"
project="$(basename "$root")"
session="$(printf '%s' "$input" | jq -r '.session_id // ""')"

if [ "$kind" = "agent" ]; then
  transcript="$(printf '%s' "$input" | jq -r '.agent_transcript_path // empty')"
  agent="$(printf '%s' "$input" | jq -r '.agent_type // "subagent"')"
  summary="$(printf '%s' "$input" | jq -r '(.last_assistant_message // "") | gsub("\\s+"; " ") | .[0:160]')"
else
  transcript="$(printf '%s' "$input" | jq -r '.transcript_path // empty')"
  agent="main"
  summary="$(printf '%s' "$input" | jq -r '"session end: " + (.reason // "")')"
fi
transcript="${transcript/#\~/$HOME}"

stats='{}'
if [ -n "$transcript" ] && [ -f "$transcript" ]; then
  stats="$(jq -s -c '
    [ .[] | select(type == "object" and .type == "assistant" and (.message.usage? != null)) ] as $a
    | ($a | group_by(.message.id) | map(last)) as $m
    | [ .[] | select(type == "object") | .timestamp? // empty | strings
        | sub("\\.[0-9]+"; "") | (try fromdateiso8601 catch empty) ] as $ts
    | {
        requests:    ($m | length),
        input:       ($m | map(.message.usage.input_tokens // 0) | add // 0),
        output:      ($m | map(.message.usage.output_tokens // 0) | add // 0),
        cache_read:  ($m | map(.message.usage.cache_read_input_tokens // 0) | add // 0),
        cache_write: ($m | map(.message.usage.cache_creation_input_tokens // 0) | add // 0),
        tool_calls:  ([ $a[] | .message.content[]? | select(type == "object" and .type == "tool_use") | .id ] | unique | length),
        duration_s:  (if ($ts | length) > 1 then (($ts | max) - ($ts | min)) else 0 end),
        model:       ([ $m[] | .message.model // empty ] | last // "")
      }' "$transcript" 2>/dev/null || echo '{}')"
  [ -z "$stats" ] && stats='{}'
fi

mkdir -p "$dir"
jq -nc \
  --arg ts "$(date -u +%Y-%m-%dT%H:%M:%SZ)" --arg kind "$kind" --arg project "$project" \
  --arg session "$session" --arg agent "$agent" --arg summary "$summary" --argjson stats "$stats" \
  '{ts: $ts, kind: $kind, project: $project, session: $session, agent: $agent, summary: $summary} + $stats' \
  >> "$dir/$project.jsonl" 2>/dev/null || true
exit 0
