# dev-system

Claude Code merkezli, tüm projelerde geçerli kişisel geliştirme ortamı. Tek kaynak bu repo; `install.sh` her şeyi yerine bağlar.

## Katmanlar

| Katman | Nerede | Ne zaman yüklenir |
| --- | --- | --- |
| **1. Global çekirdek** | `claude/` → `~/.claude/` | Her projede, her oturumda |
| **2. Stack paketleri** | `plugins/` (marketplace: `kerim-dev`) | Sadece paketin açık olduğu projelerde |
| **3. Proje şablonu** | `templates/project/` | `/new-project` ile yeni projeye kopyalanır |
| **Resmî eklentiler** | `claude-plugins-official` | `csharp-lsp`, `typescript-lsp` (user scope) |

```
claude/
  CLAUDE.md            genel talimatlar (dil, çalışma tarzı, doküman arama)
  rules/               workflow, git, security, testing — her oturumda yüklenir
  settings.json        model, izinler, hook'lar, statusline (~/.claude/settings.json'a BİRLEŞTİRİLİR)
  hooks/               guard-bash, protect-files, session-context, verify-on-stop, activity-log, notify, statusline
  agents/              code-reviewer (spec + doğruluk), security-reviewer, test-runner (haiku)
  skills/              /new-project, /spec, /adr, /handoff, /pr, /activity
bin/activity.sh        proje bazında agent / token / doğrulama raporu
plugins/
  dotnet-pack/         .NET kuralları + gözlemlenebilirlik, /ef-migration, CSharpier hook, Microsoft Learn MCP
  web-pack/            TS/React kuralları, /browser-check (Playwright CLI), Prettier hook
templates/project/     AGENTS.md, CLAUDE.md, docs/, scripts/verify.sh, .worktreeinclude,
                       _github/ (CI + Dependabot) ve _claude/ → projeye .github/ ve .claude/ olarak kopyalanır
```

## Kurulum (bir kez)

```bash
# 1) Homebrew yoksa
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# 2) Araçlar + dosya bağlantıları
cd ~/src/dev-system && bash install.sh

# 3) Claude Code (native installer, kendini günceller)
curl -fsSL https://claude.ai/install.sh | bash
claude            # /login → Pro hesabı, sonra /exit

# 4) Marketplace, MCP ve LSP eklentileri için tekrar
bash install.sh

# 5) Kontrol
bash install.sh --check
```

## Varsayılanlar ve neden

- **Model `opusplan`**: plan mode'da Opus (tasarım kararları), uygulamada Sonnet (Pro kotasını korur). Tek seferlik zor soru için mesaja `ultrathink` yaz; uzun zor iş için `/effort high`.
- **İzin modu: auto** (Claude Code varsayılanı). Rutin işlerde soru sormaz; bir sınıflandırıcı riskli adımları durdurur. `deny`/`ask` kuralları ve hook'lar auto mode'da da geçerli. Bir şeyi görmeden çalışmasın istiyorsan `Shift+Tab` ile Manual'a geç.
- **Doğrulama zorunlu**: Claude kod düzenlediyse turu bitirmeden `scripts/verify.sh fast` çalışır (Stop hook). Başarısızsa Claude hatayı görür ve düzeltmeye devam eder. Soru-cevap turlarında çalışmaz. Kapatmak için ortam değişkeni: `CLAUDE_VERIFY_ON_STOP=0`.
- **Tek doğrulama kaynağı**: `scripts/verify.sh` → Stop hook (`fast`), `/pr` ve test-runner (`full`), GitHub Actions CI (`full`) aynı script'i çalıştırır.
- **LSP**: Claude her düzenlemeden sonra C#/TS tip hatalarını derlemeden görür; sembolleri grep yerine dil sunucusuyla bulur.

## Günlük kullanım

| Ne zaman | Komut |
| --- | --- |
| Yeni proje | `claude` → `/new-project isim` |
| Yeni özellik | `/spec <fikir>` → onayla → plan mode (`Shift+Tab`) → uygula |
| Önemli teknik karar | `/adr <başlık>` (Claude kendisi de önerebilir) |
| UI değişikliğini tarayıcıda gör | `/web-pack:browser-check <akış>` |
| Bağımsız ikinci review | `/code-review` (yerleşik, konuşmayı görmemiş bir subagent) |
| Uygulamayı çalıştırıp kontrol | `/verify` (yerleşik) |
| Uzun iş, bitene kadar devam | `/goal tüm testler geçiyor ve lint temiz` |
| İş bitti | `/pr` → doğrulama + paralel review + commit + PR |
| Oturum sonu | `/handoff` → `docs/PROGRESS.md`; sonraki oturum buradan başlar |
| Paralel iş | ayrı terminalde `claude -w <isim>` (git worktree, dosyalar çakışmaz) |
| Günlerce süren iş | `/rename <isim>`, sonra `claude --resume <isim>` |
| Yanlış yöne gitti | `Esc` (durdur), `Esc Esc` / `/rewind` (geri al), 2 başarısız düzeltmeden sonra `/clear` |
| Konu değişti | `/clear` (bedava; eski bağlamı taşımaz) |
| Kota nereye gitti | `/usage`; status line'da `5h %` |
| Telefondan devam | oturumda `/remote-control` → Claude iOS uygulaması |

## Görünürlük: ne oluyor, ne harcanıyor, ne karar verildi

| Soru | Nereden bakılır | Ne zaman |
| --- | --- | --- |
| Claude şu an ne planlıyor, hangi adımda? | `Ctrl+T` → görev listesi (bekliyor / sürüyor / bitti) | Canlı |
| Hangi subagent / arka plan işi çalışıyor? | prompt altındaki agent paneli (`↑↓` seç, `Enter` ile transcript'ini aç), `/tasks` | Canlı |
| Bu oturumda tam olarak ne yapıldı? | `Ctrl+O` → transcript (her tool çağrısı, zaman damgası, kullanılan model) | Canlı |
| Bağlam ne kadar dolu, Pro limitinin ne kadarı gitti? | status line: `ctx %` · `5h %` · `7d %` | Canlı |
| Bağlamı ne dolduruyor? | `/context` | Canlı |
| Kota hangi skill / subagent / plugin / MCP'ye gitti? | `/usage` (24 saat / 7 gün, öneriler; **kesin kaynak**) | Geriye dönük |
| Bu projede hangi agent kaç kez çalıştı, ne sürdü, kaç token, doğrulama sonuçları | `/activity` veya `bash ~/src/dev-system/bin/activity.sh [--days N \| --all]` | Geriye dönük, proje bazında |
| Nasıl çalışıyorum, nerede takılıyorum? | `/insights` (HTML rapor: sürtünme noktaları, öneriler) | Ayda bir |
| Ne yapılacak? Neden böyle karar verildi? Nerede kaldık? | `docs/specs/`, `docs/adr/`, `docs/PROGRESS.md` | Kalıcı, git'te |
| Ne değişti? | `git log`, PR açıklamaları (`/pr` şablonu: Ne/Neden/Nasıl/Test) | Kalıcı |

Notlar:
- Claude Code transcript'leri ve plan mode planlarını 30 gün sonra siler. Kalıcı olması gereken her şey `docs/` altına yazılır; akışımız (spec, ADR, handoff) bunu zaten yapıyor. Aktivite kaydı `~/.local/share/dev-system/activity/` altında durur, silinmez.
- `/activity` token sayıları yerel transcript'lerden hesaplanan tahmindir. Plan limitindeki gerçek pay için `/usage` esas alınır.
- Görev listesi yeni modellerde varsayılan olarak kapalı; `settings.json` içindeki `CLAUDE_CODE_ENABLE_TODO_TOOLS=1` ile açık.

## Genişletme

Resmî öneri sırası: aynı hata iki kez → CLAUDE.md/rule; aynı prompt tekrar tekrar → skill; çıktı bağlamı dolduruyor → subagent; her seferinde olmalı → hook; ikinci repo da istiyor → plugin.

- **Yeni subagent / skill**: önce projede (`.claude/agents/`, `.claude/skills/`) dene. İkinci projede de lazımsa → stack'e özelse `plugins/<pack>/`, genelse `claude/` → `bash install.sh`.
- **Yeni stack paketi (ör. ios-pack)**: `plugins/ios-pack/.claude-plugin/plugin.json` (MCP sunucuları burada `mcpServers` altında) + `skills/` + gerekirse `hooks/hooks.json`; `plugins/.claude-plugin/marketplace.json`'a ekle; `claude plugin validate ~/src/dev-system/plugins`; projede `claude plugin install ios-pack@kerim-dev --scope project`. iOS için resmî `swift-lsp` eklentisini de kur.
- **Plugin kısıtı**: plugin'ler CLAUDE.md veya rules taşıyamaz → stack bilgisi skill olarak yazılır (`paths:` ile dosya türüne bağlı). Projeye özel kurallar projenin `.claude/rules/` klasörüne.
- `/agents` ile oluşturduğun agent'lar `~/.claude/agents/` altına gerçek dosya olarak düşer; `bash install.sh --check` bunları "repo dışı öğe" olarak gösterir.

## Opsiyonel (ihtiyaç olunca)

- **GitHub'da @claude ve otomatik PR review**: projede `claude` → `/install-github-app`. Pro aboneliğinle çalışır (OAuth token), API anahtarı gerekmez; GitHub Actions dakikası harcar.
- **Context7 API anahtarı**: anonim kullanım düşük limitle çalışır; sık kullanırsan `npx ctx7 setup` ile ücretsiz anahtar al.
- **Sandbox** (`/sandbox`): shell komutlarını OS seviyesinde sınırlar. Docker ve `gh` gibi araçlar için istisna gerektirir; şimdilik kapalı.
- **Auto mode ince ayarı**: sınıflandırıcı rutin bir işini sürekli durduruyorsa `/auto-mode-setup`.

## Bilinçli olarak eklemediklerimiz

Agent teams (deneysel, token maliyeti yüksek), GitHub MCP (`gh` CLI yeterli ve daha ucuz), Playwright MCP (kodlama ajanları için CLI + skill daha az token harcar), onlarca rule/agent içeren hazır paketler (bağlamı doldurur, Claude'un kendi yargısını bastırır).

## Güvenlik katmanları

1. `settings.json` → `deny`: `.env`, anahtarlar, `~/.ssh`, `~/.aws`… okunamaz (auto mode'da da). `ask`: push, PR, publish her zaman sorulur. `bypassPermissions` kapalı.
2. `guard-bash.sh`: sudo, `rm -rf ~`, force push, `curl | sh` engellenir; `reset --hard`, `DROP TABLE`, volume silme sorulur.
3. `protect-files.sh`: `.env`, lock dosyaları, `.git/` elle düzenlenemez. dotnet-pack ayrıca EF snapshot/designer dosyalarını korur.

Bunlar Claude'un hatalarına karşı emniyet kemeri, güvenlik sınırı değil.

## Güncelleme / sorun giderme

- Repo'da dosya değiştirdin → linkli dosyalar anında güncel. `settings.json` değiştiyse `bash install.sh` (birleştirir, eskisini `~/.claude-backup/` altına yedekler).
- Plugin değiştirdin → çalışan oturumda `/reload-plugins`.
- Ayar çalışmıyor → oturumda `/status`, terminalde `claude doctor`, `bash install.sh --check`.
- Talimat dosyaları şişti mi → oturumda `/doctor` (CLAUDE.md ve rule'lar için kısaltma önerir).
- LSP çalışmıyor → `/plugin` → Errors sekmesi; `which csharp-ls typescript-language-server`.
- Hook debug → `claude --debug`.
- iPhone push bildirimi: ntfy uygulamasını kur, `~/.config/dev-system.env` içine `NTFY_TOPIC=<tahmin-edilemez-isim>` yaz.
