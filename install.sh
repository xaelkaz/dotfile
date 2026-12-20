#!/usr/bin/env bash
# Crea los symlinks de este repo con GNU Stow.
# Uso: ./install.sh            (en tu $HOME)
#      TARGET_HOME=/tmp/x ./install.sh   (para probar en otro directorio)
#
# Si ya hay un archivo real donde va un symlink (por ejemplo el ~/.zshrc que
# crea oh-my-zsh), lo mueve a ~/.dotfiles-backup/<fecha>/ en vez de fallar.
set -euo pipefail

DOT="$(cd "$(dirname "$0")" && pwd)"
TARGET_HOME="${TARGET_HOME:-$HOME}"
BACKUP="$TARGET_HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
# --no-folding: enlaza archivo por archivo, nunca carpetas enteras. Así ~/.ssh
# o ~/.claude no terminan apuntando al repo (y llaves/estado no caen en git).
STOW=(stow -d "$DOT" --no-folding --ignore='\.DS_Store' --ignore='^README\.md$')

# Mueve al respaldo un archivo real (no symlink) que estorba.
backup_if_real() {
  local target=$1 rel
  if [ -e "$target" ] && [ ! -L "$target" ]; then
    rel="${target#"$TARGET_HOME"/}"
    mkdir -p "$BACKUP/$(dirname "$rel")"
    mv "$target" "$BACKUP/$rel"
    echo "  respaldado: ~/$rel -> $BACKUP/$rel"
  fi
}

# link <carpeta destino> <paquetes...>
link() {
  local dest=$1 pkg rel
  shift
  for pkg in "$@"; do
    while IFS= read -r rel; do
      backup_if_real "$dest/$rel"
    done < <(cd "$DOT/$pkg" && find . -type f ! -name .DS_Store ! -name README.md | sed 's|^\./||')
    "${STOW[@]}" -t "$dest" "$pkg"
  done
}

# Paquetes que van en ~/.config/<paquete>
for p in aerospace sketchybar ghostty nvim atuin zed alacritty; do
  mkdir -p "$TARGET_HOME/.config/$p"
  link "$TARGET_HOME/.config/$p" "$p"
done

# Paquetes que replican su estructura dentro de ~
mkdir -p "$TARGET_HOME/.ssh" && chmod 700 "$TARGET_HOME/.ssh"
link "$TARGET_HOME" zsh git ideavim asdf ssh claude bin

# tmux vive en ~/.tmux.conf
backup_if_real "$TARGET_HOME/.tmux.conf"
ln -sfn "$DOT/tmux/tmux.conf" "$TARGET_HOME/.tmux.conf"

echo "Symlinks creados en $TARGET_HOME"
