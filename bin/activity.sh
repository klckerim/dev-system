#!/usr/bin/env bash
# Aktivite raporu: hangi agent kaç kez çalıştı, ne kadar sürdü, ne kadar token harcadı, doğrulama sonuçları.
#
#   bash ~/src/dev-system/bin/activity.sh                 bu projenin son 7 günü
#   bash ~/src/dev-system/bin/activity.sh --days 30
#   bash ~/src/dev-system/bin/activity.sh --all           tüm projeler
#   bash ~/src/dev-system/bin/activity.sh eshop           belirli bir proje
#
# Token sayıları transcript'lerden hesaplanan tahmindir. Plan limitindeki gerçek pay için Claude Code'da /usage.
set -u

dir="${DEV_SYSTEM_ACTIVITY_DIR:-$HOME/.local/share/dev-system/activity}"
days=7
target=""
while [ $# -gt 0 ]; do
  case "$1" in
    --days) days="${2:-7}"; shift 2 ;;
    --all) target="--all"; shift ;;
    -h|--help) sed -n '2,9p' "$0"; exit 0 ;;
    *) target="$1"; shift ;;
  esac
done
if [ -z "$target" ]; then
  root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
  target="$(basename "$root")"
fi

if [ "$target" = "--all" ]; then
  files="$(ls "$dir"/*.jsonl 2>/dev/null || true)"
  label="tüm projeler"
else
  files="$dir/$target.jsonl"
  label="$target"
fi
# shellcheck disable=SC2086
if [ -z "$files" ] || ! cat $files >/dev/null 2>&1; then
  echo "Henüz kayıt yok ($label). Kayıtlar subagent'lar bittiğinde ve oturumlar kapandığında oluşur: $dir"
  exit 0
fi

# shellcheck disable=SC2086
cat $files | jq -s -r --argjson days "$days" --arg label "$label" '
  def h: if . >= 1000000 then ((. / 100000 | floor) / 10 | tostring) + "M"
         elif . >= 1000 then ((. / 100 | floor) / 10 | tostring) + "k"
         else tostring end;
  def pad($n): tostring | . + (($n - length) as $k | if $k > 0 then " " * $k else "" end);
  def dur: if . >= 3600 then ((. / 360 | floor) / 10 | tostring) + "h"
           elif . >= 60 then ((. / 60 | floor | tostring) + "m" + ((. % 60 | floor) | tostring) + "s")
           else ((. | floor | tostring) + "s") end;
  (now - $days * 86400) as $since
  | [ .[] | select((.ts | fromdateiso8601) >= $since) ] as $e
  | ($e | map(select(.kind == "agent" or .kind == "session"))) as $runs
  | ($e | map(select(.kind == "verify"))) as $v
  | "Aktivite: \($label) — son \($days) gün\n",
    ("AGENT" | pad(20)) + ("ÇALIŞMA" | pad(9)) + ("TOKEN in+out" | pad(14)) + ("CACHE OKUMA" | pad(13)) + ("ORT. SÜRE" | pad(11)) + "TOOL",
    ( $runs | group_by(.agent) | map({
        agent: (if .[0].agent == "main" then "main (oturum)" else .[0].agent end),
        runs: length,
        io: (map((.input // 0) + (.output // 0)) | add),
        cr: (map(.cache_read // 0) | add),
        avg: ((map(.duration_s // 0) | add) / length),
        tools: (map(.tool_calls // 0) | add)
      }) | sort_by(-.io)[]
      | (.agent | pad(20)) + (.runs | pad(9)) + (.io | h | pad(14)) + (.cr | h | pad(13)) + (.avg | dur | pad(11)) + (.tools | tostring) ),
    "",
    ( if ($v | length) > 0 then
        "Doğrulama (verify.sh fast): \($v | map(select(.result == "pass")) | length) geçti, \($v | map(select(.result == "fail")) | length) başarısız"
        + (($v | map(select(.result == "fail")) | last) as $f | if $f then " (son hata: \($f.ts))" else "" end)
      else "Doğrulama: bu dönemde kayıt yok" end ),
    "",
    "Son 10 olay:",
    ( $e | sort_by(.ts) | .[-10:] | reverse[]
      | "  " + (.ts[0:16] | sub("T"; " ")) + "  " + ((.agent // .kind) | pad(18))
        + ((if .kind == "verify" then .result else ((.duration_s // 0) | dur) + " · " + (((.input // 0) + (.output // 0)) | h) + " tok" end) | pad(16))
        + (.summary // "" | .[0:80]) )
'
exit 0
