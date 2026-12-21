# Brewfile: lo esencial para Rails + Heroku + Android + Neovim (y Rust para aprender).
# Instalar todo:  brew bundle --file=Brewfile
# Quitar lo que no esté aquí:  brew bundle cleanup --file=Brewfile --force
#
# Rust NO va aquí: se instala con rustup (https://rustup.rs), que crea ~/.cargo/env
# (lo carga tu .zshenv) y trae rust-analyzer, clippy y rustfmt.

# --- Taps (repositorios extra) ---
tap "epk/epk"
tap "felixkratz/formulae", "https://github.com/FelixKratz/homebrew-formulae"
tap "nikitabobko/tap"

# --- Terminal y Neovim ---
brew "neovim"
brew "tmux"
brew "stow"       # crea los symlinks de este repo (install.sh)
brew "atuin"      # historial de la shell
brew "ripgrep"    # búsqueda en Telescope (<leader>fg)
brew "fzf"
brew "lazygit"
brew "gh"         # GitHub CLI
brew "jq"
brew "wget"
brew "btop"       # monitor de procesos

# --- Ruby on Rails ---
brew "asdf"       # versiones de Ruby (.tool-versions)
brew "openssl@3"  # para compilar Ruby con asdf
brew "libyaml"    # para compilar Ruby con asdf
brew "vips"       # imágenes de Active Storage
brew "node"       # assets de Rails y LSPs de Neovim (Mason)
npm "yarn"

# --- Docker ---
# ubiqua-app-backend y torre2 corren Rails, Postgres y Redis en contenedores
# (docker compose up). Por eso no hay Postgres ni Redis instalados en la Mac.
# bootstrap.sh arranca Colima con sus recursos y conecta los plugins.
brew "colima"          # la máquina Linux donde corren los contenedores
brew "docker"          # el comando docker
brew "docker-compose"  # docker compose
brew "docker-buildx"   # lo usa docker compose build

# --- Heroku ---
brew "heroku"

# --- Compilación (gemas nativas, plugins) ---
brew "cmake"
brew "pkgconf"

# --- Android ---
cask "android-studio"          # IDE de Android
cask "temurin@17"              # JDK 17 (tu .zshrc lo busca)
cask "android-platform-tools"  # adb, fastboot
brew "scrcpy"                  # ver y controlar el teléfono Android en la Mac

# --- Escritorio: AeroSpace + SketchyBar ---
cask "nikitabobko/tap/aerospace", trusted: true
brew "felixkratz/formulae/sketchybar", trusted: true
brew "lua"             # config de SketchyBar
brew "nowplaying-cli"  # widget de música
brew "switchaudio-osx" # widget de volumen
cask "sf-symbols"

# --- Apps ---
cask "1password"
cask "raycast"
cask "obsidian"  # notas; foco y las funciones o* del .zshrc escriben en la nota diaria
cask "ghostty"   # terminal (config en ghostty/)

# --- Fuentes (solo las que usan tus configs) ---
cask "font-jetbrains-mono"        # Ghostty
cask "font-hack-nerd-font"        # VS Code
cask "font-fira-code-nerd-font"   # SketchyBar
cask "font-sf-pro"                # SketchyBar
cask "epk/epk/font-sf-mono-nerd-font", trusted: true  # SketchyBar
