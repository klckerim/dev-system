#!/usr/bin/env bash
# dev-system kurulum script'i — idempotent, istediğin kadar tekrar çalıştırabilirsin.
#
#   bash install.sh            tam kurulum (brew bundle + linkler + settings + Claude Code ayarları)
#   bash install.sh --no-brew  Homebrew adımlarını atla (sadece dosyaları bağla)
#   bash install.sh --check    hiçbir şeyi değiştirmeden durumu raporla
#
# macOS'taki /bin/bash 3.2 ile uyumlu yazıldı.
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
CONFIG_DIR="$HOME/.config"
BACKUP_DIR="$HOME/.claude-backup/$(date +%Y%m%d-%H%M%S)"
MARKETPLACE_NAME="kerim-dev"

MODE="install"
DO_BREW=1
for arg in "$@"; do
  case "$arg" in
    --check) MODE="check" ;;
    --no-brew) DO_BREW=0 ;;
    -h|--help) sed -n '2,8p' "$0"; exit 0 ;;
    *) echo "Bilinmeyen argüman: $arg" >&2; exit 1 ;;
  esac
done

ok()   { printf '  \033[32m✓\033[0m %s\n' "$*"; }
info() { printf '  \033[34m•\033[0m %s\n' "$*"; }
warn() { printf '  \033[33m!\033[0m %s\n' "$*"; }
err()  { printf '  \033[31m✗\033[0m %s\n' "$*"; }
step() { printf '\n\033[1m%s\033[0m\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }

ISSUES=0
issue() { err "$*"; ISSUES=$((ISSUES + 1)); }

backup() {
  # $1: taşınacak yol. Yedek dizininde ~/ altındaki göreli yolu korur.
  local src="$1" rel dest
  rel="${src#"$HOME"/}"
  dest="$BACKUP_DIR/$rel"
  mkdir -p "$(dirname "$dest")"
  mv "$src" "$dest"
  warn "Mevcut dosya yedeklendi: $src → $dest"
}

link_item() {
  # $1: repo'daki kaynak, $2: hedef yol
  local src="$1" dst="$2"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    [ "$MODE" = "check" ] && ok "$dst"
    return 0
  fi
  if [ "$MODE" = "check" ]; then
    if [ -L "$dst" ]; then issue "$dst başka yere bağlı: $(readlink "$dst")"
    elif [ -e "$dst" ]; then issue "$dst gerçek dosya (link olmalı). Claude Code üzerine yazmış olabilir; farkı repo'ya taşıyıp bash install.sh çalıştır."
    else issue "$dst eksik"; fi
    return 0
  fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then backup "$dst"; fi
  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
  ok "$dst → repo"
}

link_children() {
  # Klasörü komple değil, içindeki her öğeyi tek tek bağlar.
  # Böylece ~/.claude/<dir> içinde senin elle eklediğin şeyler silinmez.
  local dir="$1" item name
  [ "$MODE" = "install" ] && mkdir -p "$CLAUDE_DIR/$dir"
  for item in "$REPO/claude/$dir"/*; do
    [ -e "$item" ] || continue
    name="$(basename "$item")"
    link_item "$item" "$CLAUDE_DIR/$dir/$name"
  done
  # Repo'da olmayan (yönetilmeyen) öğeleri raporla
  if [ -d "$CLAUDE_DIR/$dir" ]; then
    for item in "$CLAUDE_DIR/$dir"/*; do
      [ -e "$item" ] || [ -L "$item" ] || continue
      name="$(basename "$item")"
      if [ ! -e "$REPO/claude/$dir/$name" ]; then
        info "Repo dışı öğe: ~/.claude/$dir/$name (kalıcı olsun istiyorsan repo'ya taşı)"
      fi
    done
  fi
}

# ---------------------------------------------------------------------------
step "0) Ortam"
OS="$(uname -s)"
if [ "$OS" != "Darwin" ] && [ "${DEV_SYSTEM_ALLOW_LINUX:-0}" != "1" ]; then
  err "Bu script macOS için yazıldı (bulunan: $OS)."; exit 1
fi
ok "OS: $OS, repo: $REPO"

# ---------------------------------------------------------------------------
step "1) Homebrew paketleri"
if [ "$MODE" = "check" ]; then
  for t in git gh jq rg fd fzf node dotnet code claude; do
    if have "$t"; then ok "$t"; else issue "$t bulunamadı"; fi
  done
elif [ "$DO_BREW" = "1" ]; then
  if ! have brew; then
    err "Homebrew kurulu değil. Önce şunu çalıştır, sonra bu script'i tekrar çalıştır:"
    echo '    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
    exit 1
  fi
  brew bundle --file "$REPO/Brewfile" || warn "brew bundle bazı paketlerde hata verdi; yukarıdaki çıktıyı kontrol et."
else
  info "--no-brew: atlandı"
fi
if ! have jq; then
  err "jq bulunamadı. Hook'lar ve settings birleştirme jq ister: brew install jq"; exit 1
fi

# ---------------------------------------------------------------------------
step "2) VS Code eklentileri"
if have code; then
  installed="$(code --list-extensions 2>/dev/null | tr '[:upper:]' '[:lower:]')"
  while IFS= read -r ext; do
    [ -z "$ext" ] && continue
    if printf '%s\n' "$installed" | grep -qx "$(printf '%s' "$ext" | tr '[:upper:]' '[:lower:]')"; then
      [ "$MODE" = "check" ] && ok "$ext"
    elif [ "$MODE" = "check" ]; then
      issue "VS Code eklentisi eksik: $ext"
    else
      code --install-extension "$ext" </dev/null >/dev/null && ok "$ext kuruldu" || warn "$ext kurulamadı"
    fi
  done < "$REPO/vscode-extensions.txt"
else
  warn "'code' komutu yok. VS Code → Cmd+Shift+P → \"Shell Command: Install 'code' command in PATH\", sonra script'i tekrar çalıştır."
fi

# ---------------------------------------------------------------------------
step "3) ~/.claude bağlantıları"
[ "$MODE" = "install" ] && chmod +x "$REPO"/claude/hooks/*.sh "$REPO"/plugins/*/scripts/*.sh
link_item "$REPO/claude/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md"
link_children rules
link_children agents
link_children skills
link_children hooks

# ---------------------------------------------------------------------------
step "4) ~/.claude/settings.json"
# settings.json'u link'lemiyoruz: Claude Code bu dosyaya kendisi de yazar (/model, plugin
# marketplace kaydı vb.) ve link'i bozabilir. Bunun yerine repo'daki ayarlar mevcut dosyanın
# ÜZERİNE birleştirilir: repo'daki anahtarlar kazanır, Claude Code'un eklediği diğer anahtarlar
# (enabledPlugins, extraKnownMarketplaces, theme...) korunur.
SETTINGS="$CLAUDE_DIR/settings.json"
jq empty "$REPO/claude/settings.json"
if [ "$MODE" = "check" ]; then
  if [ ! -f "$SETTINGS" ]; then issue "settings.json yok"
  elif ! jq empty "$SETTINGS" 2>/dev/null; then issue "settings.json geçersiz JSON"
  else
    merged="$(jq -S -s '.[0] * .[1]' "$SETTINGS" "$REPO/claude/settings.json")"
    if [ "$merged" = "$(jq -S . "$SETTINGS")" ]; then ok "settings.json repo ile uyumlu"
    else issue "settings.json repo'dan farklı → bash install.sh çalıştır"; fi
  fi
else
  mkdir -p "$CLAUDE_DIR"
  if [ -f "$SETTINGS" ] && [ ! -L "$SETTINGS" ]; then
    if ! jq empty "$SETTINGS" 2>/dev/null; then
      backup "$SETTINGS"
      cp "$REPO/claude/settings.json" "$SETTINGS"
      warn "Eski settings.json geçersiz JSON'du; repo sürümü kopyalandı."
    else
      tmp="$(mktemp)"
      # Repo kazanır; eski sürümlerin bıraktığı "defaultMode: default" (Manual) temizlenir → auto mode
      jq -s '(.[0] * .[1]) | if .permissions.defaultMode == "default" then del(.permissions.defaultMode) else . end' \
        "$SETTINGS" "$REPO/claude/settings.json" > "$tmp"
      if [ "$(jq -S . "$tmp")" = "$(jq -S . "$SETTINGS")" ]; then
        rm -f "$tmp"
        ok "settings.json zaten güncel"
      else
        mkdir -p "$BACKUP_DIR/.claude" && cp "$SETTINGS" "$BACKUP_DIR/.claude/settings.json"
        mv "$tmp" "$SETTINGS"
        ok "settings.json birleştirildi (eski hali: $BACKUP_DIR/.claude/settings.json)"
      fi
    fi
  else
    [ -L "$SETTINGS" ] && backup "$SETTINGS"
    cp "$REPO/claude/settings.json" "$SETTINGS"
    ok "settings.json oluşturuldu"
  fi
fi

# ---------------------------------------------------------------------------
step "5) ~/.config"
link_item "$REPO" "$CONFIG_DIR/dev-system"
ENV_FILE="$CONFIG_DIR/dev-system.env"
if [ -f "$ENV_FILE" ]; then
  [ "$MODE" = "check" ] && ok "$ENV_FILE"
elif [ "$MODE" = "install" ]; then
  mkdir -p "$CONFIG_DIR"
  cp "$REPO/dev-system.env.example" "$ENV_FILE"
  chmod 600 "$ENV_FILE"
  ok "$ENV_FILE oluşturuldu (iPhone bildirimi için NTFY_TOPIC'i doldurabilirsin)"
else
  info "$ENV_FILE yok (opsiyonel)"
fi

# ---------------------------------------------------------------------------
step "6) Git global ayarları"
if have git; then
  excludes="$(git config --global core.excludesFile || true)"
  if [ -z "$excludes" ]; then
    excludes="$CONFIG_DIR/git/ignore"
    [ "$MODE" = "install" ] && git config --global core.excludesFile "$excludes"
  fi
  excludes="${excludes/#\~/$HOME}"
  if [ "$MODE" = "install" ]; then
    mkdir -p "$(dirname "$excludes")"; touch "$excludes"
    while IFS= read -r line; do
      [ -z "$line" ] && continue
      grep -qxF "$line" "$excludes" || echo "$line" >> "$excludes"
    done < "$REPO/git/ignore"
    ok "Global gitignore: $excludes"
  fi
  for key in user.name user.email; do
    if [ -z "$(git config --global "$key" || true)" ]; then
      issue "git $key ayarlı değil → git config --global $key \"...\""
    else
      ok "git $key: $(git config --global "$key")"
    fi
  done
fi

# ---------------------------------------------------------------------------
step "7) Dil araçları (formatter, language server, browser CLI)"
dotnet_tool() {
  # $1: komut adı, $2: NuGet paket adı
  if have "$1" || [ -x "$HOME/.dotnet/tools/$1" ]; then
    ok "$1"
  elif [ "$MODE" = "install" ]; then
    dotnet tool install -g "$2" >/dev/null && ok "$1 kuruldu" || warn "$1 kurulamadı (dotnet tool install -g $2)"
  else
    issue "$1 yok (dotnet tool install -g $2)"
  fi
}
npm_tool() {
  # $1: komut adı, $2...: npm paketleri
  local cmd="$1"; shift
  if have "$cmd"; then
    ok "$cmd"
  elif [ "$MODE" = "install" ]; then
    npm install -g "$@" >/dev/null 2>&1 && ok "$cmd kuruldu" || warn "$cmd kurulamadı (npm install -g $*)"
  else
    issue "$cmd yok (npm install -g $*)"
  fi
}
if have dotnet; then
  dotnet_tool csharpier csharpier
  dotnet_tool csharp-ls csharp-ls
  # shellcheck disable=SC2088  # "~" burada sadece mesaj metni
  case ":$PATH:" in
    *":$HOME/.dotnet/tools:"*) ok "~/.dotnet/tools PATH'te" ;;
    *) issue "~/.dotnet/tools PATH'te değil (csharp-ls bulunamaz). ~/.zprofile'a ekle: export PATH=\"\$PATH:\$HOME/.dotnet/tools\"" ;;
  esac
else
  info "dotnet yok, .NET araçları atlandı"
fi
if have npm; then
  npm_tool typescript-language-server typescript-language-server typescript
  npm_tool playwright-cli @playwright/cli@latest
else
  info "npm yok, web araçları atlandı"
fi

# ---------------------------------------------------------------------------
step "8) Claude Code: plugin marketplace + MCP"
if have claude; then
  if claude plugin marketplace list 2>/dev/null | grep -q "$MARKETPLACE_NAME"; then
    ok "Marketplace kayıtlı: $MARKETPLACE_NAME"
  elif [ "$MODE" = "install" ]; then
    claude plugin marketplace add "$REPO/plugins" && ok "Marketplace eklendi: $MARKETPLACE_NAME" \
      || warn "Marketplace eklenemedi: claude plugin marketplace add $REPO/plugins"
  else
    issue "Marketplace kayıtlı değil"
  fi
  # Resmî code intelligence (LSP) eklentileri — Claude düzenlemeden sonra tip hatalarını görür,
  # sembolleri grep yerine dil sunucusuyla bulur. Sadece eşleşen dosya düzenlenince başlar.
  plugins_installed="$(claude plugin list 2>/dev/null || true)"
  for p in csharp-lsp typescript-lsp; do
    if printf '%s' "$plugins_installed" | grep -q "$p@claude-plugins-official"; then
      ok "LSP plugin: $p"
    elif [ "$MODE" = "install" ]; then
      claude plugin install "$p@claude-plugins-official" >/dev/null 2>&1 && ok "LSP plugin kuruldu: $p" \
        || warn "$p kurulamadı: Claude Code içinde /plugin install $p@claude-plugins-official"
    else
      issue "LSP plugin yok: $p"
    fi
  done
  if claude mcp get context7 >/dev/null 2>&1; then
    ok "MCP: context7 (user scope)"
  elif [ "$MODE" = "install" ]; then
    claude mcp add --scope user --transport http context7 https://mcp.context7.com/mcp >/dev/null \
      && ok "MCP eklendi: context7" || warn "context7 eklenemedi"
  else
    issue "MCP context7 yok"
  fi
else
  warn "Claude Code kurulu değil. Kur, giriş yap, sonra script'i tekrar çalıştır:"
  echo '    curl -fsSL https://claude.ai/install.sh | bash'
  echo '    claude        # ilk açılışta /login ile Pro hesabınla giriş yap'
fi

# ---------------------------------------------------------------------------
step "Özet"
if [ "$MODE" = "check" ]; then
  if [ "$ISSUES" -eq 0 ]; then ok "Her şey yerinde."; else err "$ISSUES sorun bulundu."; exit 1; fi
else
  [ -d "$BACKUP_DIR" ] && info "Yedekler: $BACKUP_DIR"
  [ "$ISSUES" -gt 0 ] && warn "$ISSUES uyarı var (yukarıda)."
  ok "Kurulum tamam. Kontrol: bash install.sh --check"
fi
