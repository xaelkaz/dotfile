-- Teléfono Android conectado por cable. Solo aparece cuando hay uno:
--   verde    listo: al hacer clic abre su pantalla en la Mac (comando `cel`)
--   naranja  falta tocar "Permitir" en el teléfono para autorizar esta Mac
local colors = require("colors")
local settings = require("settings")

local CEL = os.getenv("HOME") .. "/.local/bin/cel"

local cel = sbar.add("item", "widgets.cel", {
    position = "right",
    drawing = false,
    update_freq = 10,
    icon = {
        string = "\u{F011C}", -- teléfono (Nerd Font)
        padding_left = 8,
        font = {
            family = settings.font.text,
            size = 16.0
        }
    },
    label = {
        padding_right = 8,
        font = {
            family = settings.font.text,
            size = 12.0
        }
    },
    background = {
        color = colors.bg1,
        border_width = 1,
        height = settings.items.height,
        corner_radius = settings.items.corner_radius
    }
})

local padding = sbar.add("item", "widgets.cel.padding", {
    position = "right",
    drawing = false,
    width = settings.group_paddings
})

-- El teléfono que abre el clic (el primero listo)
local primero = nil

local function mostrar(visible, color, texto)
    cel:set({
        drawing = visible,
        icon = {
            color = color
        },
        label = {
            string = texto
        },
        background = {
            border_color = color
        }
    })
    padding:set({
        drawing = visible
    })
end

local function actualizar()
    -- Una línea por teléfono: código  estado  nombre
    sbar.exec(CEL .. " estado 2>/dev/null", function(salida)
        local listos, sin_permiso = {}, 0
        if type(salida) == "string" then
            for serial, estado, nombre in salida:gmatch("([^\t\n]+)\t([^\t\n]+)\t([^\n]*)") do
                if estado == "device" then
                    table.insert(listos, {
                        serial = serial,
                        nombre = nombre ~= "" and nombre or serial
                    })
                elseif estado == "unauthorized" then
                    sin_permiso = sin_permiso + 1
                end
            end
        end

        primero = listos[1]
        if #listos == 1 then
            mostrar(true, colors.green, listos[1].nombre)
        elseif #listos > 1 then
            mostrar(true, colors.green, #listos .. " teléfonos")
        elseif sin_permiso > 0 then
            mostrar(true, colors.orange, "toca Permitir")
        else
            -- Sin teléfonos, o solo alguno "offline" a medio conectar: `cel lista` lo explica
            mostrar(false, colors.grey, "")
        end
    end)
end

cel:subscribe({"forced", "routine", "system_woke"}, actualizar)

cel:subscribe("mouse.clicked", function(_)
    if primero and primero.serial:match("^[%w%.:_%-]+$") then
        sbar.exec(CEL .. " '" .. primero.serial .. "'")
    end
end)
