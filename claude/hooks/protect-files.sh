#!/usr/bin/env bash
# PreToolUse(Edit|Write): hassas ve üretilmiş dosyaların elle düzenlenmesini engeller.
set -u

input="$(cat)"
command -v jq >/dev/null 2>&1 || exit 0
path="$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty')"
[ -z "$path" ] && exit 0
name="$(basename "$path")"

deny() {
  echo "protect-files engelledi ($path): $1" >&2
  exit 2
}

case "$name" in
  .env.example|.env.sample|.env.template) ;;
  .env|.env.*) deny "Ortam/secret dosyası. Değişkeni .env.example'a ekle, değeri ben gireceğim." ;;
  *.pem|*.key|*.pfx|*.p12|id_rsa*|id_ed25519*) deny "Anahtar/sertifika dosyası." ;;
  appsettings.Production.json) deny "Production ayarları elle düzenlenmez." ;;
  package-lock.json|pnpm-lock.yaml|yarn.lock|bun.lockb|packages.lock.json|Podfile.lock|Package.resolved)
    deny "Lock dosyası elle düzenlenmez; paket yöneticisini kullan." ;;
esac

case "$path" in
  */.git/*) deny ".git içi elle düzenlenmez; git komutlarını kullan." ;;
  */secrets/*) deny "secrets klasörü." ;;
esac

exit 0
