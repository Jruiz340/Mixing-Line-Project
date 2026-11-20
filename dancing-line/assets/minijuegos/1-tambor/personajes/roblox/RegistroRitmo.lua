--!strict
--[[
	RegistroRitmo (ModuleScript) · Mixing Line · minijuegos de ritmo
	Fusiona los golems y personajes ÚNICOS de los minijuegos en las tablas que ya lee ConstruirAnimal
	(GolemsData / PersonajesData), sin editar esos archivos. require() devuelve siempre la misma tabla,
	así que basta con llamar a RegistroRitmo.registrar() UNA vez (cliente y servidor) antes de construir.

	Colocación (misma carpeta que ConstruirAnimal, p. ej. ReplicatedStorage.Animales):
	  GolemsDataRitmo, PersonajesDataRitmo, RegistroRitmo, PersonajesTambor, DialogosTambor
	  Clips/golem_metronomo, Clips/maestra_celestina, Clips/don_garzon

	Requisito: que existan los ModuleScripts GolemsData y PersonajesData en esa carpeta (ConstruirAnimal
	usa {} si faltan; en ese caso crea un GolemsData/PersonajesData que devuelva {} para que el registro funcione).
]]
local RegistroRitmo = {}
local hecho = false

local function fusionar(destinoNombre: string, origenNombre: string): number
	local carpeta = script.Parent :: Instance
	local mDestino = carpeta:FindFirstChild(destinoNombre)
	local mOrigen = carpeta:FindFirstChild(origenNombre)
	if not (mDestino and mOrigen) then
		warn(("[RegistroRitmo] falta %s o %s en %s"):format(destinoNombre, origenNombre, carpeta:GetFullName()))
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
	local a = fusionar("GolemsData", "GolemsDataRitmo")
	local b = fusionar("PersonajesData", "PersonajesDataRitmo")
	hecho = (a + b) > 0
	return hecho
end

return RegistroRitmo
