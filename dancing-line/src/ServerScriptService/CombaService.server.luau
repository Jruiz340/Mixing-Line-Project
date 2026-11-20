--[[
	CombaService (19/11/2026): arranca LA COMBA DE LOS GOLEMS en el servidor
	(Minijuegos/CombaServidor: cola de hasta 12, rondas, juicio de los saltos
	con CombaPatrones y el remoto CombaRemoto) cuando el lobby ya tiene su zona.
]]
local Minijuegos = script.Parent:WaitForChild("Minijuegos")
local CS = require(Minijuegos:WaitForChild("CombaServidor"))

task.spawn(function()
	local lobby = workspace:WaitForChild("Lobby", 120)
	local zona = lobby and lobby:WaitForChild("Game_comba", 60)
	zona = zona and zona:WaitForChild("Zona_CombaGolems", 30)
	if not zona then
		warn("[CombaService] no está la zona de la Comba en el lobby")
		return
	end
	CS.iniciar(zona)
end)
