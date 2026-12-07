#!/usr/bin/env bash
# Status line: model · proje (branch) · context % · Pro limitleri (5 saatlik / haftalık)
# Örnek: Sonnet · eshop (feat/cart) · ctx 34% · 5h 41% · 7d 12%
set -u
input="$(cat)"
command -v jq >/dev/null 2>&1 || { echo "jq yok"; exit 0; }

model="$(printf '%s' "$input" | jq -r '.model.display_name // "?"')"
dir="$(printf '%s' "$input" | jq -r '.workspace.current_dir // .cwd // empty')"
ctx="$(printf '%s' "$input" | jq -r '.context_window.used_percentage // empty' | cut -d. -f1)"
five="$(printf '%s' "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty' | cut -d. -f1)"
week="$(printf '%s' "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty' | cut -d. -f1)"

out="$model"
if [ -n "$dir" ]; then
  out="$out · $(basename "$dir")"
  branch="$(git -C "$dir" branch --show-current 2>/dev/null || true)"
  [ -n "$branch" ] && out="$out ($branch)"
fi
[ -n "$ctx" ] && out="$out · ctx ${ctx}%"
[ -n "$five" ] && out="$out · 5h ${five}%"
[ -n "$week" ] && out="$out · 7d ${week}%"
printf '%s\n' "$out"
