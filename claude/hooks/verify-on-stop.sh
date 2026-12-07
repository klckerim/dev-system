#!/usr/bin/env bash
# "Bitti" demeden önce doğrulama — Claude Code'un önerdiği Stop hook deseni.
#
#   verify-on-stop.sh mark   PostToolUse(Edit|Write): Claude kod dosyası değiştirdi → oturum için işaret koy
#   verify-on-stop.sh        Stop: işaret varsa projenin `scripts/verify.sh fast` komutunu çalıştır.
#                            Başarısızsa exit 2 → Claude turu bitiremez, hatayı görüp düzeltir.
#
# Sadece Claude bu oturumda kod düzenlediyse ve projede scripts/verify.sh varsa çalışır;
# soru-cevap turlarında hiç maliyeti yoktur. Kapatmak için: CLAUDE_VERIFY_ON_STOP=0
set -u

input="$(cat)"
[ "${CLAUDE_VERIFY_ON_STOP:-1}" = "0" ] && exit 0
command -v jq >/dev/null 2>&1 || exit 0

session="$(printf '%s' "$input" | jq -r '.session_id // "nosession"' | tr -cd '[:alnum:]-_')"
state_dir="${TMPDIR:-/tmp}/claude-verify"
marker="$state_dir/$session.dirty"

if [ "${1:-}" = "mark" ]; then
  f="$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty')"
  case "$f" in
    ''|*.md|*.txt|*/docs/*) exit 0 ;;
  esac
  mkdir -p "$state_dir" && touch "$marker"
  exit 0
fi

[ -f "$marker" ] || exit 0

cwd="$(printf '%s' "$input" | jq -r '.cwd // empty')"
[ -z "$cwd" ] && cwd="${CLAUDE_PROJECT_DIR:-$PWD}"
root="$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null || printf '%s' "$cwd")"
script="$root/scripts/verify.sh"
if [ ! -f "$script" ]; then
  rm -f "$marker"
  exit 0
fi

log_verify() {
  # Sonucu aktivite kaydına yaz (bin/activity.sh raporunda görünür)
  local adir="${DEV_SYSTEM_ACTIVITY_DIR:-$HOME/.local/share/dev-system/activity}" project
  project="$(basename "$root")"
  mkdir -p "$adir" 2>/dev/null || return 0
  jq -nc --arg ts "$(date -u +%Y-%m-%dT%H:%M:%SZ)" --arg project "$project" --arg session "$session" \
    --arg result "$1" --arg summary "$2" \
    '{ts: $ts, kind: "verify", project: $project, session: $session, agent: "verify", result: $result, summary: $summary}' \
    >> "$adir/$project.jsonl" 2>/dev/null || true
}

if out="$(cd "$root" && bash "$script" fast 2>&1)"; then
  rm -f "$marker"
  log_verify pass ""
  exit 0
fi
log_verify fail "$(printf '%s\n' "$out" | grep -m1 -iE 'error|fail' | cut -c1-120)"

{
  echo "scripts/verify.sh fast başarısız. Turu bitirmeden önce düzelt (ya da neden düzeltilemediğini açıkla):"
  printf '%s\n' "$out" | tail -n 60
} >&2
exit 2
