#!/usr/bin/env bash
# scripts/verify.sh — "çalışıyor mu?" sorusunun projedeki TEK cevabı.
#
#   bash scripts/verify.sh fast   build + typecheck + lint   (Claude Code Stop hook'u, kod düzenlemeden sonra)
#   bash scripts/verify.sh full   fast + testler + web build  (CI, /pr, test-runner)
#
# Stack'i kendisi algılar: kökteki *.sln/*.slnx ve kökteki ya da bir alt klasördeki package.json.
# Projeye özel kontrolleri en alttaki bölüme ekle. Hızlı tut: fast mod her kod düzenlemesinden sonra çalışır.
set -euo pipefail

MODE="${1:-fast}"
case "$MODE" in
  fast|full) ;;
  *) echo "usage: scripts/verify.sh [fast|full]" >&2; exit 64 ;;
esac
cd "$(dirname "$0")/.."

ran=0
step() { printf '\n==> %s\n' "$*"; }

# --- .NET -------------------------------------------------------------------
sln=""
for f in ./*.slnx ./*.sln; do
  if [ -f "$f" ]; then sln="$f"; break; fi
done
if [ -n "$sln" ]; then
  ran=1
  step "dotnet build $sln"
  dotnet build "$sln" --nologo -v quiet
  if [ "$MODE" = "full" ]; then
    step "dotnet test $sln"
    dotnet test "$sln" --nologo --no-build
  fi
fi

# --- Node / web (repo kökü ve birinci seviye klasörler: web/, frontend/ ...) ----
for pkg in package.json */package.json; do
  [ -f "$pkg" ] || continue
  dir="$(dirname "$pkg")"
  ran=1
  if [ ! -d "$dir/node_modules" ]; then
    if [ "$MODE" = "full" ]; then
      step "npm ci ($dir)"
      (cd "$dir" && npm ci)
    else
      echo "skip $dir: node_modules yok (npm install çalıştır)" >&2
      continue
    fi
  fi
  step "typecheck + lint ($dir)"
  (cd "$dir" && npm run --if-present typecheck && npm run --if-present lint)
  if [ "$MODE" = "full" ]; then
    step "test + build ($dir)"
    (cd "$dir" && npm run --if-present test && npm run --if-present build)
  fi
done

# --- Project-specific checks (add below) --------------------------------------


if [ "$ran" = "0" ]; then
  echo "verify.sh: .NET solution veya package.json bulunamadı; kontrol edilecek bir şey yok." >&2
fi
echo
echo "verify.sh ($MODE): OK"
