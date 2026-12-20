-- Issue en foco y su reloj, en el centro de la barra. Lo maneja el comando
-- `foco` (bin/.local/bin/foco): se oculta cuando no hay ningún issue en foco y
-- al hacer clic abre el issue en el navegador.
local colors = require("colors")
local settings = require("settings")

local ESTADO = os.getenv("HOME") .. "/.local/state/foco/actual"
local MAX_TITULO = 32

-- `foco` lo dispara cada vez que empiezas o paras un issue
sbar.add("event", "foco_change")

local foco = sbar.add("item", "foco", {
    position = "center",
    drawing = false,
    updates = true,
    update_freq = 30,
    icon = {
        string = "\u{F051B}", -- reloj (Nerd Font)
        color = colors.yellow,
        padding_left = 10,
        font = {
            family = settings.font.text,
            size = 16.0
        }
    },
    label = {
        color = colors.white,
        padding_right = 10,
        font = {
            family = settings.font.text,
            style = settings.font.style_map["Bold"],
            size = 13.0
        }
    },
    background = {
        color = colors.bg1,
        border_color = colors.yellow,
        border_width = 1,
        height = settings.items.height,
        corner_radius = settings.items.corner_radius
    }
})

-- Una línea: inicio  repo  número  url  título
local function leer_estado()
    local archivo = io.open(ESTADO, "r")
    if not archivo then
        return nil
    end
    local linea = archivo:read("l")
    archivo:close()
    local inicio, repo, numero, url, titulo = (linea or ""):match("^(%d+)\t([^\t]+)\t([^\t]+)\t([^\t]+)\t(.*)$")
    if not inicio then
        return nil
    end
    return {
        inicio = tonumber(inicio),
        repo = repo,
        numero = numero,
        url = url,
        titulo = titulo
    }
end

local function recortar(texto, max)
    local largo = utf8.len(texto)
    if largo and largo > max then
        return texto:sub(1, utf8.offset(texto, max + 1) - 1) .. "…"
    end
    return texto
end

local function actualizar()
    local estado = leer_estado()
    if not estado then
        foco:set({
            drawing = false
        })
        return
    end
    local segundos = math.max(0, os.time() - estado.inicio)
    foco:set({
        drawing = true,
        label = {
            string = string.format("#%s %s  %d:%02d", estado.numero, recortar(estado.titulo, MAX_TITULO),
                segundos // 3600, segundos % 3600 // 60)
        }
    })
end

foco:subscribe({"forced", "routine", "system_woke", "foco_change"}, actualizar)

foco:subscribe("mouse.clicked", function(_)
    local estado = leer_estado()
    if estado and estado.url:match("^https://github%.com/[%w%-%._/]+$") then
        sbar.exec("open '" .. estado.url .. "'")
    end
end)
