export ZSH="$HOME/.oh-my-zsh"
export EDITOR="nvim"
export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH"
export PATH="/Applications/Postgres.app/Contents/Versions/latest/bin:$PATH"

ZSH_THEME="eastwood"

plugins=(
  git
  zsh-autosuggestions
  jsontools
  command-not-found
  colored-man-pages
  copypath
  tmux
  web-search
  ruby
)

source $ZSH/oh-my-zsh.sh

eval "$(atuin init zsh)"

alias vim="nvim"

alias gwip='git add -A; git rm $(git ls-files --deleted) 2> /dev/null; git commit --no-verify --no-gpg-sign --message "--wip-- [skip ci]"'

alias gunwip='git rev-list --max-count=1 --format="%s" HEAD | grep -q "\--wip--" && git reset HEAD~1'

alias python=python3

# Similar to `gunwip` but recursive "Unwips" all recent `--wip--` commits not just the last one
function gunwipall() {
  local _commit=$(git log --grep='--wip--' --invert-grep --max-count=1 --format=format:%H)

  # Check if a commit without "--wip--" was found and it's not the same as HEAD
  if [[ "$_commit" != "$(git rev-parse HEAD)" ]]; then
    git reset $_commit || return 1
  fi
}



if JAVA_HOME_17=$(/usr/libexec/java_home -v 17 2>/dev/null) && "$JAVA_HOME_17/bin/java" -version 2>&1 | grep -q 'version "17\.'; then
  export JAVA_HOME="$JAVA_HOME_17"
  export PATH="$JAVA_HOME/bin:$PATH"
elif [ -x "/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/java" ]; then
  export JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
  export PATH="$JAVA_HOME/bin:$PATH"
fi

[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"

# Added by Antigravity
export PATH="/Users/xbernikov/.antigravity/antigravity/bin:$PATH"

########################################
# Obsidian CLI: tasks con timestamps
# - ot <cliente> "<texto>"  -> crea task con created time
# - ohoy [cliente]          -> pendientes de HOY, con su número de línea
# - ocli [cliente]          -> pendientes en TODO el vault (nota:línea)
# - ostats [cliente]        -> cuántas pendientes y completadas
# - odaily_path             -> path ABS del daily de hoy
# - odone <line_number>     -> marca done (la línea sale en ohoy)
# Sin cliente, ohoy/ocli/ostats toman las tareas de todos los clientes.
########################################

# ot CLIENTE "texto"
ot () {
  local client="$1"; shift
  local text="$*"
  local ts
  ts="$(date +%H:%M)"
  obsidian daily:append content="- [ ] ${text} #cli/${client} [c=${ts}]"
}

# _otareas CLIENTE <filtros de "obsidian tasks">
# Saca "nota<TAB>línea<TAB>tarea" de las tareas con #cli/CLIENTE (o
# cualquier #cli/ si CLIENTE va vacío). #cli/zuma no se confunde con
# #cli/zumapro, y Zuma = zuma, como en Obsidian. Lo que no sea una tarea
# (p. ej. "Obsidian no está abierto") sale por stderr para que no pase
# como "0 tareas".
_otareas () {
  local client="$1"; shift
  command obsidian tasks "$@" format=tsv | command awk -F'\t' -v cli="$client" '
    BEGIN { cli = tolower(cli)
            pat = (cli == "") ? "#cli/[[:alnum:]_-]" : "#cli/" cli "([^[:alnum:]_-]|$)" }
    NF >= 4 { if (tolower($2) ~ pat) print $(NF-1) "\t" $NF "\t" $2; next }
    $0 != "" && $0 != "No tasks found." { print > "/dev/stderr" }'
}

# pendientes HOY: "línea  tarea" (la línea es la que pide odone)
ohoy () {
  _otareas "$1" daily todo | command cut -f2-
}

# pendientes en TODO el vault: "nota:línea  tarea"
ocli () {
  _otareas "$1" todo | command awk -F'\t' '{ print $1 ":" $2 "\t" $3 }'
}

# cuántas pendientes y completadas
ostats () {
  local pend hechas
  pend=$(_otareas "$1" todo | command wc -l | command tr -d ' ')
  hechas=$(_otareas "$1" done | command wc -l | command tr -d ' ')
  echo "Pendientes:  $pend"
  echo "Completadas: $hechas"
}

# Path absoluto del vault activo
ovault_path () {
  command obsidian vault info=path | command tail -n 1
}

# Path absoluto del daily de hoy (vault + path relativo)
odaily_path () {
  local rel vault
  rel="$(command obsidian daily:path | command tail -n 1)"  # ej: Daily/2026-02-11.md (no abre la nota)
  vault="$(ovault_path)"
  echo "${vault%/}/${rel}"
}

# odone LINEA
# - cambia - [ ] -> - [x]
odone () { obsidian task daily line=$1 done; }



# Added by Antigravity CLI installer
export PATH="/Users/xbernikov/.local/bin:$PATH"

# Added by Antigravity IDE
export PATH="/Users/xbernikov/.antigravity-ide/antigravity-ide/bin:$PATH"

# >>> railway initialize >>>
if [ -f "$HOME/.railway/env" ]; then source "$HOME/.railway/env"; fi
# <<< railway initialize <<<
