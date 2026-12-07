#!/usr/bin/env bash
# PostToolUse(Edit|Write): düzenlenen web dosyasını projenin KENDİ prettier'ı ile formatlar.
# Dosyanın klasöründen proje köküne kadar yukarı çıkıp node_modules/.bin/prettier arar
# (monorepo'da web/ alt klasörü de çalışır). Prettier kurulu değilse hiçbir şey yapmaz.
set -u
input="$(cat)"
command -v jq >/dev/null 2>&1 || exit 0
f="$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty')"
case "$f" in
  *.ts|*.tsx|*.js|*.jsx|*.mjs|*.cjs|*.json|*.css|*.scss|*.html|*.md|*.yml|*.yaml) ;;
  *) exit 0 ;;
esac
case "$f" in */node_modules/*) exit 0 ;; esac
[ -f "$f" ] || exit 0

root="${CLAUDE_PROJECT_DIR:-$PWD}"
d="$(dirname "$f")"
prettier=""
while :; do
  if [ -x "$d/node_modules/.bin/prettier" ]; then prettier="$d/node_modules/.bin/prettier"; break; fi
  [ "$d" = "$root" ] || [ "$d" = "/" ] && break
  d="$(dirname "$d")"
done
[ -z "$prettier" ] && exit 0

if ! out="$("$prettier" --write --log-level warn "$f" 2>&1)"; then
  echo "prettier: $f formatlanamadı: $out" >&2
  exit 1
fi
exit 0
