#!/usr/bin/env bash
# PreToolUse(Bash) guard.
#   deny → exit 2, gerekçe stderr'e (Claude görür, komut çalışmaz)
#   ask  → JSON permissionDecision "ask" (her durumda sana sorulur, auto mode'da bile)
# settings.json'daki permission kurallarının ikinci savunma hattıdır; güvenlik sınırı değildir.
set -u

input="$(cat)"
if ! command -v jq >/dev/null 2>&1; then
  echo "guard-bash: jq bulunamadı, kontrol atlandı (brew install jq)" >&2
  exit 1
fi
cmd="$(printf '%s' "$input" | jq -r '.tool_input.command // empty')"
[ -z "$cmd" ] && exit 0

deny() {
  echo "guard-bash engelledi: $1" >&2
  exit 2
}
ask() {
  jq -n --arg r "guard-bash: $1" \
    '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "ask", permissionDecisionReason: $r}}'
  exit 0
}
has()  { printf '%s' "$cmd" | grep -Eq -- "$1"; }
hasi() { printf '%s' "$cmd" | grep -Eiq -- "$1"; }

# Kelime başlangıcı: satır başı, boşluk veya kabuk ayırıcıları
B='(^|[[:space:];&|(`])'

# --- Kesin engeller -----------------------------------------------------------
has "${B}sudo[[:space:]]" && deny "sudo kullanılamaz. Gerekirse komutu kendin çalıştır."

# rm -r/-R: kök, home veya çalışma klasörünün tamamı hedefleniyorsa engelle
if has "${B}rm[[:space:]]" && has "${B}rm[[:space:]].*(-[[:alnum:]]*[rR]|--recursive)"; then
  set -f
  for tok in $cmd; do
    tok="${tok%\"}"; tok="${tok#\"}"; tok="${tok%\'}"; tok="${tok#\'}"
    # Tırnaklar bilinçli: token'daki literal ~ ve $HOME ile eşleşmeli
    # shellcheck disable=SC2088,SC2016
    case "$tok" in
      /|/\*|'~'|'~/'|'~/*'|'$HOME'|'$HOME/'|'$HOME/*'|'${HOME}'|\*|.|./|./\*|..|../)
        set +f
        deny "rm -r ile kök/home/tüm klasör hedeflenmiş ('$tok'). Silinecek yolu açıkça belirt."
        ;;
    esac
  done
  set +f
fi

# force push (--force-with-lease hariç; o normal push gibi sorulur)
if has "${B}git[[:space:]].*push"; then
  if has "(--force([[:space:]]|$)|[[:space:]]-f([[:space:]]|$)|[[:space:]]\+[[:alnum:]_./-]+)"; then
    deny "force push yasak. Gerekiyorsa --force-with-lease öner ve bana sor."
  fi
fi

has "(curl|wget)[^|]*\|[[:space:]]*(ba|z)?sh([[:space:]]|$)" \
  && deny "İnternetten indirilen script doğrudan shell'e pipe edilemez. Önce indir, incele."
has "${B}chmod[[:space:]]+(-R[[:space:]]+)?(0?777|a\+rwx)" && deny "chmod 777 yasak."
has "${B}(mkfs|diskutil[[:space:]]+(erase|partition)|dd[[:space:]]+.*of=/dev/)" && deny "Disk seviyesinde yıkıcı komut."

# --- Onay gerektirenler -------------------------------------------------------
has "${B}git[[:space:]]+commit.*--no-verify" && ask "--no-verify ile pre-commit hook'ları atlanıyor."
has "${B}git[[:space:]]+reset[[:space:]].*--hard" && ask "git reset --hard commit edilmemiş değişiklikleri siler."
has "${B}git[[:space:]]+clean[[:space:]]+-[[:alnum:]]*f" && ask "git clean takip edilmeyen dosyaları siler."
has "${B}git[[:space:]]+(checkout|restore)[[:space:]]+(--[[:space:]]+)?\.([[:space:]]|$)" && ask "Çalışma klasöründeki değişiklikler geri alınacak."
has "${B}git[[:space:]]+branch[[:space:]]+-D" && ask "Merge edilmemiş branch silinebilir."
has "${B}git[[:space:]]+stash[[:space:]]+(drop|clear)" && ask "Stash kalıcı olarak silinecek."
hasi "(drop[[:space:]]+(database|table|schema)|truncate[[:space:]]+table)" && ask "Yıkıcı SQL komutu."
has "${B}dotnet[[:space:]]+ef[[:space:]]+database[[:space:]]+drop" && ask "Veritabanı silinecek."
has "${B}docker[[:space:]]+(system|volume|image|container)[[:space:]]+prune" && ask "Docker kaynakları toplu silinecek."
has "${B}docker[[:space:]]+volume[[:space:]]+rm" && ask "Docker volume (veri) silinecek."
has "${B}docker[[:space:]]+compose[[:space:]]+down.*(-v|--volumes)" && ask "Compose volume'ları (veri) silinecek."
has "${B}gh[[:space:]]+repo[[:space:]]+delete" && ask "GitHub reposu silinecek."

exit 0
