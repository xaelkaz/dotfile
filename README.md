# dotfiles

Configuración personal para macOS, gestionada con [GNU Stow](https://www.gnu.org/software/stow/): los archivos reales viven en este repo y Stow crea symlinks hacia `~` y `~/.config`, de modo que todo queda versionado con git y editable desde un solo lugar.

## Contenido

| Paquete      | Destino                    | Descripción |
| ------------ | -------------------------- | ----------- |
| `Brewfile`   | —                          | Fórmulas, casks y taps de Homebrew (`brew bundle`) |
| `aerospace`  | `~/.config/aerospace`      | [AeroSpace](https://github.com/nikitabobko/AeroSpace) — tiling window manager |
| `sketchybar` | `~/.config/sketchybar`     | [SketchyBar](https://github.com/FelixKratz/SketchyBar) — barra de estado (Lua + plugins `.sh`, integrada con AeroSpace) |
| `ghostty`    | `~/.config/ghostty`        | Terminal [Ghostty](https://ghostty.org) |
| `alacritty`  | `~/.config/alacritty`      | Terminal Alacritty (tema Catppuccin) |
| `nvim`       | `~/.config/nvim`           | Neovim con lazy.nvim — LSP, Telescope, Treesitter, Harpoon, rustaceanvim, DAP |
| `atuin`      | `~/.config/atuin`          | [Atuin](https://atuin.sh) — historial de shell |
| `zed`        | `~/.config/zed`            | Editor Zed (`settings.json`) |
| `zsh`        | `~`                        | `.zshrc`, `.zprofile`, `.zshenv` (oh-my-zsh, asdf, funciones de Obsidian…) |
| `git`        | `~`                        | `.gitconfig` y `~/.config/git/ignore` |
| `ssh`        | `~`                        | Solo `~/.ssh/config` — **las llaves no van en el repo** |
| `asdf`       | `~`                        | `.tool-versions` |
| `ideavim`    | `~`                        | `.ideavimrc` (Android Studio / JetBrains) |
| `claude`     | `~`                        | Claude Code: solo `~/.claude/settings.json` |
| `tmux`       | `~/.tmux.conf`             | tmux con TPM (prefix `C-a`, tokyo-night, resurrect + continuum) |
| `vscode`     | copia manual               | `settings.json` y `keybindings.json` de VS Code |
| `skhd`, `yabai` | —                       | Legacy, reemplazados por AeroSpace |

## Instalación en una Mac nueva

```bash
# 1. Homebrew
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)"

# 2. Llave SSH (restaurar ~/.ssh/id_ed25519 desde el respaldo, o crear una nueva
#    con `ssh-keygen -t ed25519` y agregarla en GitHub)
chmod 600 ~/.ssh/id_ed25519

# 3. Clonar el repo
git clone git@github.com:xaelkaz/dotfile.git ~/dotfile
cd ~/dotfile

# 4. Instalar todo lo de Homebrew
brew bundle --file=Brewfile

# 5. oh-my-zsh (el .zshrc lo usa) — sin que reemplace el .zshrc
RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
rm -f ~/.zshrc ~/.zprofile   # los genera el instalador / macOS; los reemplaza el symlink

# 6. Crear los symlinks
./install.sh

# 7. VS Code
cp vscode/*.json ~/Library/Application\ Support/Code/User/

# 8. tmux: plugins con TPM
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm   # luego prefix + I dentro de tmux
```

`install.sh` usa `stow --no-folding`, así que enlaza archivo por archivo y nunca una carpeta entera (por ejemplo, `~/.ssh` o `~/.claude` siguen siendo carpetas reales). Si Stow se queja de un archivo que ya existe, bórralo o muévelo y vuelve a correr el script.

## Uso diario

```bash
cd ~/dotfile

# Actualizar el Brewfile después de instalar o quitar algo
brew bundle dump --file=Brewfile --force

# Re-crear symlinks tras añadir archivos nuevos a un paquete
./install.sh
```

Como los symlinks apuntan al repo, basta editar cualquier config, hacer `git add` y `commit` aquí.

## Notas

- **SketchyBar** requiere Lua y los helpers compilados en `sketchybar/helpers` (`make` dentro de esa carpeta).
- **Neovim**: lazy.nvim instala los plugins automáticamente al primer arranque (`lazy-lock.json` fija las versiones).
- **Claude Code**: los skills no se versionan aquí. Se instalan desde sus repos para que se mantengan actualizados: los de Android desde [android/skills](https://github.com/android/skills) (con `android skills add`) y los de Compose de skydoves desde su repo. Los que sincroniza claude.ai vuelven solos al iniciar sesión.
