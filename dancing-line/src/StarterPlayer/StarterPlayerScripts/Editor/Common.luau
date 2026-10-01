--[[
	Common
	Lo que usan todas las partes del editor: las medidas de la interfaz
	(la camara las necesita para encuadrar en el hueco libre), el aviso de
	errores (report/guard) y utilidades pequenas.

	Parte del editor (ver Editor/init.luau).
]]

local Common = {}

-- El estado del editor abierto (nil si esta cerrado); lo pone init.
local S = nil
function Common.bind(state)
	S = state
end

-- Medidas de la interfaz (ver buildUI): alto de la barra superior, ancho
-- de las columnas, alto del dock y de la linea de tiempo, y el margen.
local TOP_H, COL_W, DOCK_H, TIMELINE_H, MARGIN = 44, 118, 152, 36, 10

-- El id de cada objeto del escenario dentro del editor (lo pone History).
-- No viaja a los datos del nivel: LevelData solo copia los atributos de
-- Stage.
local EDITOR_ID = "EditorId"

-- Cuanto se puede alejar la camara: un nivel largo mide cientos de studs
-- en diagonal y hay que poder verlo entero.
local MAX_ZOOM = 2500
----------------------------------------------------------------------
-- Estado del editor (todo en una tabla: un solo registro)
----------------------------------------------------------------------


--[[
	Un fallo dentro del editor no puede dejarlo mudo: se avisa en la barra
	de estado (una vez, no en cada frame) y el detalle va a la consola. El
	editor sigue en pie para poder guardar lo que haya.
]]
local function report(where, err)
	warn(string.format("[Editor] %s: %s", where, tostring(err)))
	if S and S.status and S.lastError ~= where then
		S.lastError = where
		S.status(string.format("Falló %s. El detalle está en la consola (F9).", where), "danger")
	end
end

-- Envuelve una accion del editor: si revienta, se ve y no se lleva por
-- delante el resto de la sesion.
local function guard(where, fn)
	return function(...)
		local ok, err = pcall(fn, ...)
		if not ok then
			report(where, err)
		end
	end
end

local function deepCopy(value)
	if typeof(value) ~= "table" then
		return value
	end
	local out = {}
	for k, v in pairs(value) do
		out[k] = deepCopy(v)
	end
	return out
end

local function snap(n, step)
	return math.floor(n / step + 0.5) * step
end

-- Numero escrito por una persona: acepta coma decimal ("12,5").
local function parseNumber(text)
	return tonumber((tostring(text):gsub(",", ".")))
end

Common.TOP_H = TOP_H
Common.COL_W = COL_W
Common.DOCK_H = DOCK_H
Common.TIMELINE_H = TIMELINE_H
Common.MARGIN = MARGIN
Common.MAX_ZOOM = MAX_ZOOM
Common.report = report
Common.guard = guard
Common.deepCopy = deepCopy
Common.snap = snap
Common.parseNumber = parseNumber

Common.EDITOR_ID = EDITOR_ID

return Common
