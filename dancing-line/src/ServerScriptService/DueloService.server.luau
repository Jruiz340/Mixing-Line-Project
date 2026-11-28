--[[
	DueloService (28/11/2026): arranca EL DUELO DE LÍNEAS en el servidor
	(Minijuegos/DueloServidor: cola de hasta 4, bots de relleno, rondas al
	compás, validación de los giros y el remoto DueloRemoto) cuando el lobby ya
	tiene su zona.
]]
local Minijuegos = script.Parent:WaitForChild("Minijuegos")
local DS = require(Minijuegos:WaitForChild("DueloServidor"))

task.spawn(function()
	local lobby = workspace:WaitForChild("Lobby", 120)
	local zona = lobby and lobby:WaitForChild("Game_duelo", 60)
	zona = zona and zona:WaitForChild("Zona_DueloLineas", 30)
	if not zona then
		warn("[DueloService] no está la zona del Duelo en el lobby")
		return
	end
	DS.iniciar(zona)
end)
