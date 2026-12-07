#!/usr/bin/env bash
# PreToolUse(Edit|Write): EF Core'un ürettiği migration designer ve snapshot dosyalarını korur.
set -u
input="$(cat)"
command -v jq >/dev/null 2>&1 || exit 0
f="$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty')"

case "$f" in
  */Migrations/*.Designer.cs|*ModelSnapshot.cs)
    echo "EF Core tarafından üretilen dosya ($f). Elle düzenleme; 'dotnet ef migrations add/remove' kullan (ef-migration skill'i)." >&2
    exit 2
    ;;
esac
exit 0
