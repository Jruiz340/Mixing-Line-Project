--[[
	OrquestaService (28/11/2026): arranca LA ORQUESTA DEL GRANERO en el servidor
	(Minijuegos/OrquestaServidor: el atril del director, la pieza al compás, la
	validación de entradas y palmas, la Ovación y el remoto OrquestaRemoto)
	cuando el lobby ya tiene su zona.
]]
local Minijuegos = script.Parent:WaitForChild("Minijuegos")
local OS = require(Minijuegos:WaitForChild("OrquestaServidor"))

task.spawn(function()
	local lobby = workspace:WaitForChild("Lobby", 120)
	local zona = lobby and lobby:WaitForChild("Game_orquesta", 60)
	zona = zona and zona:WaitForChild("Zona_OrquestaGranero", 30)
	if not zona then
		warn("[OrquestaService] no está la zona de la Orquesta en el lobby")
		return
	end
	OS.iniciar(zona)
end)
