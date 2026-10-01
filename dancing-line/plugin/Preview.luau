--[[
	Preview
	La pestana "Probar": pedirle al juego que, al darle a Play, entre
	directo al nivel elegido desde el segundo del cursor (girando sola si
	se quiere), sin lobby ni menu. Se pide con atributos del Workspace, que
	el cliente lee al arrancar (ver LineClient). Reintentar dentro del juego
	vuelve al mismo segundo, para iterar sobre un pasaje.
]]

local State = require(script.Parent.State)
local Widgets = require(script.Parent.Widgets)
local Route = require(script.Parent.Route)

local Preview = {}

local function isSet()
	local id = workspace:GetAttribute("DL_PreviewLevel")
	return typeof(id) == "string" and id ~= ""
end

function Preview.tab(parent)
	local col = Widgets.column(parent, 8, 10)
	Widgets.title(col, "Probar en el juego")
	Widgets.hint(col, "Prepara la previsualizacion y despues pulsa Play (F5). El juego entra directo al nivel desde el segundo indicado. Si el escenario esta abierto para editar, se guarda solo al darle a Play.")

	local status = Widgets.status(col)
	local auto = true
	local fromCursor = true

	local function paint()
		if isSet() then
			status(string.format("Preparado: %s desde %.2f s%s. Pulsa Play.", tostring(workspace:GetAttribute("DL_PreviewLevel")),
				tonumber(workspace:GetAttribute("DL_PreviewStart")) or 0,
				workspace:GetAttribute("DL_PreviewAuto") == true and ", girando sola" or ""), "ok")
		else
			status("Sin previsualizacion: Play entra por el lobby, como un jugador.", nil)
		end
	end

	Widgets.toggle(col, "La linea gira sola (autoplay)", true, function(v) auto = v end)
	Widgets.toggle(col, "Empezar en el tiempo del cursor (si no, desde 0)", true, function(v) fromCursor = v end)

	Widgets.button(col, "Preparar previsualizacion", function()
		if not State.levelId then
			status("Elige un nivel en la pestana Ruta.", "warn")
			return
		end
		workspace:SetAttribute("DL_PreviewLevel", State.levelId)
		workspace:SetAttribute("DL_PreviewStart", fromCursor and State.time or 0)
		workspace:SetAttribute("DL_PreviewAuto", auto)
		paint()
	end, { primary = true })

	Widgets.button(col, "Quitar previsualizacion (Play normal)", function()
		workspace:SetAttribute("DL_PreviewLevel", nil)
		workspace:SetAttribute("DL_PreviewStart", nil)
		workspace:SetAttribute("DL_PreviewAuto", nil)
		paint()
	end)

	Widgets.separator(col)
	Widgets.title(col, "Antes de probar")
	Widgets.hint(col, "1. Guarda el escenario (o dejalo abierto: se guarda solo).\n2. La ruta dibujada y el cursor se quitan solos al arrancar.\n3. Config.showTiming muestra la precision de cada giro; Config.autoPlay lo pone esta pestana.")
	Widgets.button(col, "Guardar escenario ahora", function()
		Route.saveScene(status)
	end, { height = 28, size = 12 })

	paint()
end

return Preview
