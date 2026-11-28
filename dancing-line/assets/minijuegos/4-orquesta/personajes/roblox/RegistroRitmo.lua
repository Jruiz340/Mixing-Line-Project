--!strict
--[[
	RegistroRitmo (ModuleScript) · Mixing Line · minijuegos de ritmo · v4 (sustituye a las de 1-tambor, 2-comba y 3-duelo; compatible)
	Fusiona los golems y personajes ÚNICOS de TODOS los minijuegos de ritmo en las tablas que ya lee ConstruirAnimal
	(GolemsData / PersonajesData), sin editar esos archivos. require() devuelve siempre la misma tabla,
	así que basta con llamar a RegistroRitmo.registrar() UNA vez (cliente y servidor) antes de construir.

	Fuentes (las que existan en la carpeta; las que falten se ignoran):
	  GolemsData      <- GolemsDataRitmo (Tambor), GolemsDataComba (Comba), GolemsDataDuelo (Duelo), GolemsDataOrquesta (Orquesta), GolemsDataCampanas (Campanería)
	  PersonajesData  <- PersonajesDataRitmo (Tambor), PersonajesDataComba (Comba), PersonajesDataDuelo (Duelo), PersonajesDataOrquesta (Orquesta), PersonajesDataCampanas (Campanería)
	Para añadir otro minijuego: añade su módulo a FUENTES.

	Colocación (misma carpeta que ConstruirAnimal, p. ej. ReplicatedStorage.Animales).
]]
local RegistroRitmo = {}
local hecho = false

RegistroRitmo.FUENTES = {
	GolemsData = { "GolemsDataRitmo", "GolemsDataComba", "GolemsDataDuelo", "GolemsDataOrquesta", "GolemsDataCampanas" },
	PersonajesData = { "PersonajesDataRitmo", "PersonajesDataComba", "PersonajesDataDuelo", "PersonajesDataOrquesta", "PersonajesDataCampanas" },
}

local function fusionar(destinoNombre: string, origenNombre: string): number
	local carpeta = script.Parent :: Instance
	local mDestino = carpeta:FindFirstChild(destinoNombre)
	local mOrigen = carpeta:FindFirstChild(origenNombre)
	if not mOrigen then return 0 end
	if not mDestino then
		warn(("[RegistroRitmo] falta %s en %s (crea un ModuleScript que devuelva {})"):format(destinoNombre, carpeta:GetFullName()))
		return 0
	end
	local destino = require(mDestino :: ModuleScript) :: any
	local origen = require(mOrigen :: ModuleScript) :: any
	local n = 0
	for k, v in origen do
		if destino[k] == nil then
			destino[k] = v
			n += 1
		end
	end
	return n
end

function RegistroRitmo.registrar(): boolean
	if hecho then return true end
	local total = 0
	for destino, fuentes in RegistroRitmo.FUENTES do
		for _, f in fuentes do total += fusionar(destino, f) end
	end
	hecho = total > 0
	return hecho
end

return RegistroRitmo
