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
| `bin`        | `~/.local/bin`             | Scripts propios: `foco` (reloj por issue de GitHub) y `cel` (teléfono Android en la Mac) |
| `tmux`       | `~/.tmux.conf`             | tmux con TPM (prefix `C-a`, tokyo-night, resurrect + continuum) |
| `vscode`     | copia manual               | `settings.json` y `keybindings.json` de VS Code |
| `skhd`, `yabai` | —                       | Legacy, reemplazados por AeroSpace |

## Instalación en una Mac nueva

```bash
# 1. Command Line Tools (git, make). Se abre una ventana: espera a que termine.
xcode-select --install

# 2. Llave SSH desde el respaldo (o crea una nueva con `ssh-keygen -t ed25519`
#    y agrégala en GitHub)
mkdir -p ~/.ssh && chmod 700 ~/.ssh
cp <respaldo>/ssh/id_ed25519 <respaldo>/ssh/id_ed25519.pub ~/.ssh/
chmod 600 ~/.ssh/id_ed25519 && chmod 644 ~/.ssh/id_ed25519.pub

# 3. Clonar el repo y correr el bootstrap
git clone git@github.com:xaelkaz/dotfile.git ~/dotfile
cd ~/dotfile && ./bootstrap.sh
```

`bootstrap.sh` hace todo lo demás, en este orden: Homebrew, `brew bundle`, symlinks (`install.sh`), oh-my-zsh y zsh-autosuggestions, Rust con rust-analyzer, SbarLua y la fuente de íconos de SketchyBar, oculta la barra de menús de macOS y el Dock, conecta los plugins de Docker y arranca Colima, plugins de tmux (TPM), Ruby con asdf, plugins de Neovim, y arranca SketchyBar y AeroSpace. Cada paso revisa primero si ya está hecho, así que se puede volver a correr sin miedo; `./bootstrap.sh --check` solo muestra qué falta.

Al final imprime lo que macOS no deja automatizar: el permiso de Accesibilidad de AeroSpace, iniciar sesión en apps y `gh auth login` / `heroku login`.

`install.sh` usa `stow --no-folding`, así que enlaza archivo por archivo y nunca una carpeta entera (por ejemplo, `~/.ssh` o `~/.claude` siguen siendo carpetas reales). Si ya hay un archivo real donde va un symlink, lo mueve a `~/.dotfiles-backup/<fecha>/` en vez de fallar.

VS Code (opcional, no está en el Brewfile): `cp vscode/*.json ~/Library/Application\ Support/Code/User/`

## Uso diario

```bash
cd ~/dotfile

# El Brewfile se edita a mano (agregar o quitar una línea) y luego:
brew bundle --file=Brewfile                    # instala lo que falte
brew bundle cleanup --file=Brewfile --force    # desinstala lo que no esté en él
# (no uses `brew bundle dump --force`: borra los comentarios y mete todo lo instalado)

# Re-crear symlinks tras añadir archivos nuevos a un paquete
./install.sh
```

Como los symlinks apuntan al repo, basta editar cualquier config, hacer `git add` y `commit` aquí.

### foco: reloj por issue

`foco` lleva el tiempo que le dedicas a cada issue de GitHub y lo muestra en el centro de SketchyBar (clic para abrir el issue). Necesita `gh auth login`.

```bash
foco                 # elegir uno de tus issues abiertos de una lista
foco <link>          # el issue de ese link, desde cualquier carpeta
foco 2363            # el #2363 del repo de esta carpeta, o de tus issues asignados
foco rama            # crear o cambiar a la rama "2363-titulo" en el repo de esta carpeta
foco off             # parar el reloj
foco hoy             # horas por issue de hoy
foco semana          # horas de la semana por sprint y por issue
```

`foco semana` agrupa los issues por su campo **Sprint** de GitHub Projects (el de los tableros de la organización). Para leer los tableros, `gh` necesita un permiso más, una sola vez: `gh auth refresh -s read:project`. Sin ese permiso o sin internet, muestra todo bajo "Sin sprint" y avisa. Si el campo se llama distinto en tus tableros, ponle el nombre en `FOCO_CAMPO_SPRINT`.

El reloj va por issue, no por repo: si un issue toca el backend y la app, sigue corriendo mientras pasas de una carpeta a otra, y `foco rama` crea la misma rama en cada repo. Cambiar de issue guarda el tiempo del anterior.

El tiempo se guarda en `~/.local/state/foco/registro.tsv` y en la nota diaria de Obsidian de la bóveda que tengas abierta, en una sección `## Foco` antes de `## Notas` (una línea por issue con su link, y el total). Si la nota del día no existe, `foco` la crea con tu plantilla. Solo reescribe las líneas `- ⏱ …`: lo que escribas tú en esa sección se queda.

### cel: el teléfono Android en la Mac

`cel` abre la pantalla de tu teléfono en una ventana de la Mac con [scrcpy](https://github.com/Genymobile/scrcpy): lo usas con el mouse y el teclado, copias y pegas entre los dos, y arrastras un APK a la ventana para instalarlo. AeroSpace deja esa ventana flotando, con su forma de teléfono.

```bash
cel              # abrir el teléfono (si hay varios, eliges de una lista)
cel galaxy       # el teléfono cuyo nombre o código contiene "galaxy"
cel grabar       # abrirlo y grabar un video en ~/Movies/cel (para mostrar un bug)
cel lista        # tus teléfonos conectados y qué le falta a cada uno
cel -S           # las opciones con - pasan a scrcpy (-S apaga la pantalla del teléfono)
```

El teléfono necesita la depuración USB activada y haber autorizado esta Mac (el aviso "¿Permitir depuración USB?" la primera vez que lo conectas). Cuando hay uno conectado aparece un ícono en SketchyBar: verde si está listo (clic para abrirlo) y naranja si falta tocar Permitir.

### Docker con Colima: Postgres y Redis del backend

`ubiqua-app-backend` y `torre2` corren Rails, Postgres 16 y Redis en contenedores, así que la Mac no tiene Postgres ni Redis instalados. [Colima](https://github.com/abiosoft/colima) es la pequeña máquina Linux donde corren esos contenedores: gratis, sin ventana, con 4 núcleos y 8 GB, y arranca sola al iniciar sesión.

```bash
docker compose up               # dentro del repo: levanta Rails, Postgres, Redis...
docker compose down             # los apaga (los datos se quedan)
colima status                   # ¿está prendida la máquina de Docker?
brew services stop colima       # apagarla si necesitas la memoria (start la vuelve a prender)
```

## Notas

- **SketchyBar**: `bootstrap.sh` instala SbarLua y `sketchybar-app-font`; los helpers de `sketchybar/helpers` se compilan solos al arrancar la barra.
- **Neovim**: lazy.nvim instala los plugins automáticamente al primer arranque (`lazy-lock.json` fija las versiones).
- **Claude Code**: los skills no se versionan aquí. Se instalan desde sus repos para que se mantengan actualizados: los de Android desde [android/skills](https://github.com/android/skills) (con `android skills add`) y los de Compose de skydoves desde su repo. Los que sincroniza claude.ai vuelven solos al iniciar sesión.
