#!/usr/bin/env bash
# PostToolUse(Edit|Write): düzenlenen .cs dosyasını CSharpier ile formatlar.
# Sadece projede .csharpierrc* varsa çalışır (başkasının reposunu toplu formatlamamak için).
set -u
input="$(cat)"
command -v jq >/dev/null 2>&1 || exit 0
f="$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty')"
case "$f" in *.cs) ;; *) exit 0 ;; esac
[ -f "$f" ] || exit 0

root="${CLAUDE_PROJECT_DIR:-$PWD}"
ls "$root"/.csharpierrc* >/dev/null 2>&1 || exit 0

bin="$(command -v csharpier 2>/dev/null || true)"
[ -z "$bin" ] && [ -x "$HOME/.dotnet/tools/csharpier" ] && bin="$HOME/.dotnet/tools/csharpier"
[ -z "$bin" ] && exit 0

if ! out="$("$bin" format "$f" 2>&1)"; then
  # Format hatası genelde sözdizimi hatası demektir; Claude'a göster ama işlemi durdurma
  echo "csharpier: $f formatlanamadı: $out" >&2
  exit 1
fi
exit 0
