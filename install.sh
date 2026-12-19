#!/usr/bin/env bash
# Crea los symlinks de este repo con GNU Stow.
# Uso: ./install.sh            (en tu $HOME)
#      TARGET_HOME=/tmp/x ./install.sh   (para probar en otro directorio)
set -euo pipefail

DOT="$(cd "$(dirname "$0")" && pwd)"
TARGET_HOME="${TARGET_HOME:-$HOME}"
# --no-folding: enlaza archivo por archivo, nunca carpetas enteras. Así ~/.ssh
# o ~/.claude no terminan apuntando al repo (y llaves/estado no caen en git).
STOW=(stow -d "$DOT" --no-folding --ignore='\.DS_Store' --ignore='^README\.md$')

# Paquetes que van en ~/.config/<paquete>
for p in aerospace sketchybar ghostty nvim atuin zed alacritty; do
  mkdir -p "$TARGET_HOME/.config/$p"
  "${STOW[@]}" -t "$TARGET_HOME/.config/$p" "$p"
done

# Paquetes que replican su estructura dentro de ~
mkdir -p "$TARGET_HOME/.ssh" && chmod 700 "$TARGET_HOME/.ssh"
"${STOW[@]}" -t "$TARGET_HOME" zsh git ideavim asdf ssh claude

# tmux vive en ~/.tmux.conf
ln -sfn "$DOT/tmux/tmux.conf" "$TARGET_HOME/.tmux.conf"

echo "Symlinks creados en $TARGET_HOME"
