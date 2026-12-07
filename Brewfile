# dev-system Brewfile — kurulum: brew bundle --file ~/src/dev-system/Brewfile
# Zaten kurulu olan uygulamalar (Homebrew dışından kurulmuş olsa bile) atlanır.

# --- Temel CLI araçları ---
brew "git"
brew "gh"          # GitHub CLI (PR, issue, repo) — GitHub MCP yerine bunu kullanıyoruz
brew "jq"          # hook script'leri ve statusline için zorunlu
brew "ripgrep"
brew "fd"
brew "fzf"
brew "tree"
brew "shellcheck"  # hook script'lerini değiştirirsen kontrol için

# --- Runtime'lar ---
brew "node" unless system("command -v node >/dev/null 2>&1")   # npx: Playwright MCP, prettier
cask "dotnet-sdk" unless File.exist?("/usr/local/share/dotnet/dotnet")

# --- Uygulamalar ---
cask "visual-studio-code" unless File.exist?("/Applications/Visual Studio Code.app")
# Docker Desktop zaten varsa OrbStack kurulmaz (iki container runtime çakışır)
cask "orbstack" unless File.exist?("/Applications/Docker.app") || File.exist?("/Applications/OrbStack.app")
