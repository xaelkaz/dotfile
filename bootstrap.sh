#!/usr/bin/env bash
# Deja una Mac recién formateada lista con un solo comando.
#
# Uso:  ./bootstrap.sh           instala lo que falte
#       ./bootstrap.sh --check   solo muestra qué está listo y qué falta
#
# Se puede correr las veces que quieras: cada paso primero revisa si ya está
# hecho y, si lo está, lo salta.
#
# Antes de correrlo (no se puede automatizar):
#   1. xcode-select --install          (git y compiladores)
#   2. Restaurar la llave SSH en ~/.ssh (ver README)
#   3. git clone git@github.com:xaelkaz/dotfile.git ~/dotfile
set -euo pipefail

DOT="$(cd "$(dirname "$0")" && pwd)"
CHECK_ONLY=false
[ "${1:-}" = "--check" ] && CHECK_ONLY=true

# Carga Homebrew en este script (en una Mac nueva aún no está en el PATH).
load_brew() { [ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"; return 0; }
load_brew

FAILED=()

# run_step "nombre" funcion_que_revisa funcion_que_instala [critico]
# Si el paso ya está hecho lo salta; si no, lo ejecuta. Un paso crítico que
# falla detiene todo, porque los siguientes dependen de él.
run_step() {
  local name=$1 check=$2 action=$3 critical=${4:-}
  if "$check" >/dev/null 2>&1; then
    echo "✓ $name"
    return 0
  fi
  if $CHECK_ONLY; then
    echo "· $name (falta)"
    return 0
  fi
  echo "→ $name"
  # La subshell con set -e hace que el paso se corte en el primer error.
  set +e
  ( set -e; "$action" )
  local rc=$?
  set -e
  if [ $rc -ne 0 ]; then
    echo "✗ $name falló (código $rc)"
    [ -n "$critical" ] && exit $rc
    FAILED+=("$name")
  fi
}

# --- Command Line Tools: git, make, compiladores ---
has_clt() { xcode-select -p; }
install_clt() {
  xcode-select --install
  echo "Termina la instalación que se abrió y vuelve a correr ./bootstrap.sh"
  return 1
}

# --- Homebrew ---
has_brew() { [ -x /opt/homebrew/bin/brew ]; }
install_brew() {
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
}

# --- Todo lo del Brewfile ---
has_bundle() { brew bundle check --file="$DOT/Brewfile"; }
install_bundle() { brew bundle --file="$DOT/Brewfile"; }

# --- Symlinks con Stow (install.sh respalda lo que estorbe) ---
has_links() {
  [ -L "$HOME/.zshrc" ] && [ -L "$HOME/.gitconfig" ] && [ -L "$HOME/.config/nvim/init.lua" ]
}
install_links() { "$DOT/install.sh"; }

# --- oh-my-zsh, sin que toque tu .zshrc ni cambie de shell ---
has_omz() { [ -d "$HOME/.oh-my-zsh" ]; }
install_omz() {
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
}

AUTOSUGG="$HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions"
has_autosugg() { [ -d "$AUTOSUGG" ]; }
install_autosugg() { git clone --depth 1 https://github.com/zsh-users/zsh-autosuggestions "$AUTOSUGG"; }

# --- Rust con rustup, sin que edite tus archivos de zsh (.zshenv ya carga ~/.cargo/env) ---
has_rust() { "$HOME/.cargo/bin/rustup" component list --installed | grep -q '^rust-analyzer'; }
install_rust() {
  if [ ! -x "$HOME/.cargo/bin/rustup" ]; then
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
  fi
  "$HOME/.cargo/bin/rustup" component add rust-analyzer
}

# --- SketchyBar: librería Lua y fuente de íconos ---
has_sbarlua() { [ -f "$HOME/.local/share/sketchybar_lua/sketchybar.so" ]; }
install_sbarlua() {
  local tmp
  tmp="$(mktemp -d)"
  git clone --depth 1 https://github.com/FelixKratz/SbarLua.git "$tmp"
  make -C "$tmp" install
  rm -rf "$tmp"
}

APP_FONT="$HOME/Library/Fonts/sketchybar-app-font.ttf"
has_app_font() { [ -f "$APP_FONT" ]; }
install_app_font() {
  curl -fL -o "$APP_FONT" \
    https://github.com/kvndrsslr/sketchybar-app-font/releases/download/v2.0.5/sketchybar-app-font.ttf
}

# --- macOS: ocultar la barra de menús y el Dock (SketchyBar y AeroSpace usan ese espacio) ---
has_macos_prefs() {
  [ "$(defaults read NSGlobalDomain _HIHideMenuBar)" = 1 ] &&
    [ "$(defaults read com.apple.dock autohide)" = 1 ]
}
apply_macos_prefs() {
  defaults write NSGlobalDomain _HIHideMenuBar -bool true
  defaults write com.apple.dock autohide -bool true
  killall Dock
  echo "  Cierra sesión y vuelve a entrar para que la barra de menús se oculte en todas las apps."
}

has_sketchybar_running() { brew services info sketchybar --json | jq -e '.[0].running'; }
start_sketchybar() { brew services start sketchybar; }

# --- Docker: que "docker compose" y "docker buildx" encuentren sus plugins de Homebrew ---
# ~/.docker/config.json no va en el repo: "docker login" guarda credenciales ahí.
DOCKER_CFG="$HOME/.docker/config.json"
DOCKER_PLUGINS=/opt/homebrew/lib/docker/cli-plugins
has_docker_plugins() { jq -e --arg d "$DOCKER_PLUGINS" '(.cliPluginsExtraDirs // []) | index($d)' "$DOCKER_CFG"; }
install_docker_plugins() {
  local tmp
  mkdir -p "$HOME/.docker"
  [ -s "$DOCKER_CFG" ] || echo '{}' > "$DOCKER_CFG"
  tmp="$(mktemp)"
  jq --arg d "$DOCKER_PLUGINS" \
    '.cliPluginsExtraDirs = (((.cliPluginsExtraDirs // []) + [$d]) | unique)' "$DOCKER_CFG" > "$tmp"
  mv "$tmp" "$DOCKER_CFG"
}

# --- Colima: la máquina Linux de Docker (4 núcleos, 8 GB); arranca sola al iniciar sesión ---
has_colima_running() { brew services info colima --json | jq -e '.[0].running'; }
start_colima() {
  # El primer arranque crea la máquina y guarda sus recursos; desde ahí la
  # maneja brew services con esos mismos recursos. --ssh-config=false: que no
  # edite ~/.ssh/config, que es un archivo de este repo.
  if ! colima list -j 2>/dev/null | grep -q '"name":"default"'; then
    colima start --cpu 4 --memory 8 --ssh-config=false
    colima stop
  fi
  brew services start colima
}

# --- tmux: TPM y los plugins de tmux.conf ---
TPM="$HOME/.tmux/plugins/tpm"
has_tmux_plugins() {
  local p
  [ -d "$TPM" ] || return 1
  # Cada "set -g @plugin 'usuario/repo'" debe tener su carpeta en ~/.tmux/plugins
  for p in $(sed -n "s/^set -g @plugin '\([^']*\)'.*/\1/p" "$DOT/tmux/tmux.conf"); do
    [ -d "$HOME/.tmux/plugins/${p##*/}" ] || return 1
  done
}
install_tmux_plugins() {
  [ -d "$TPM" ] || git clone --depth 1 https://github.com/tmux-plugins/tpm "$TPM"
  "$TPM/bin/install_plugins"
}

# --- Ruby con asdf (versión de .tool-versions) ---
RUBY_VERSION="$(awk '$1 == "ruby" { print $2 }' "$DOT/asdf/.tool-versions")"
has_ruby() { [ -d "${ASDF_DATA_DIR:-$HOME/.asdf}/installs/ruby/$RUBY_VERSION" ]; }
install_ruby() {
  asdf plugin list | grep -qx ruby || asdf plugin add ruby
  echo "  Compilando Ruby $RUBY_VERSION: tarda varios minutos."
  asdf install ruby "$RUBY_VERSION"
}

# --- Neovim: plugins de lazy.nvim en las versiones de lazy-lock.json ---
LAZY_DIR="$HOME/.local/share/nvim/lazy"
has_nvim_plugins() {
  local p
  for p in $(jq -r 'keys[]' "$DOT/nvim/lazy-lock.json"); do
    [ -d "$LAZY_DIR/$p" ] || return 1
  done
}
install_nvim_plugins() { nvim --headless "+Lazy! install" +qa; }

# --- AeroSpace ---
has_aerospace_running() { pgrep -xq AeroSpace; }
start_aerospace() { open -a AeroSpace; }

run_step "Command Line Tools"           has_clt               install_clt          critico
run_step "Homebrew"                     has_brew              install_brew         critico
load_brew
run_step "Paquetes del Brewfile"        has_bundle            install_bundle       critico
run_step "Symlinks del repo"            has_links             install_links        critico
run_step "oh-my-zsh"                    has_omz               install_omz
run_step "zsh-autosuggestions"          has_autosugg          install_autosugg
run_step "Rust + rust-analyzer"         has_rust              install_rust
run_step "SbarLua (SketchyBar)"         has_sbarlua           install_sbarlua
run_step "Fuente de íconos (SketchyBar)" has_app_font         install_app_font
run_step "Barra de menús y Dock ocultos" has_macos_prefs      apply_macos_prefs
run_step "SketchyBar corriendo"         has_sketchybar_running start_sketchybar
run_step "Plugins de Docker"            has_docker_plugins    install_docker_plugins
run_step "Colima (Docker) corriendo"    has_colima_running    start_colima
run_step "Plugins de tmux"              has_tmux_plugins      install_tmux_plugins
run_step "Ruby $RUBY_VERSION"           has_ruby              install_ruby
run_step "Plugins de Neovim"            has_nvim_plugins      install_nvim_plugins
run_step "AeroSpace abierto"            has_aerospace_running start_aerospace

$CHECK_ONLY && exit 0

echo
if [ ${#FAILED[@]} -gt 0 ]; then
  echo "Fallaron: ${FAILED[*]}. Revisa el error arriba y vuelve a correr ./bootstrap.sh"
fi
cat <<'EOF'
Lo que queda a mano (macOS no deja automatizarlo):
  - AeroSpace: Ajustes del Sistema > Privacidad y seguridad > Accesibilidad > activar AeroSpace
  - Iniciar sesión en 1Password y Raycast
  - gh auth login  y  heroku login
  - Abre una terminal nueva para que cargue la configuración de zsh
EOF
