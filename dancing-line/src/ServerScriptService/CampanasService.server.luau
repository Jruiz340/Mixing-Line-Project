--[[
	CampanasService (28/11/2026): arranca LA CAMPANERÍA en el servidor
	(Minijuegos/CampanasServidor: los círculos de las 6 campanas, la espera,
	la canción al compás con los autómatas, la validación de los toques, las
	frases, el pago y el remoto CampanasRemoto) cuando el lobby ya tiene su zona.
]]
local Minijuegos = script.Parent:WaitForChild("Minijuegos")
local CS = require(Minijuegos:WaitForChild("CampanasServidor"))

task.spawn(function()
	local lobby = workspace:WaitForChild("Lobby", 120)
	local zona = lobby and lobby:WaitForChild("Game_campanas", 60)
	if not zona then
		warn("[CampanasService] no está la zona de la Campanería en el lobby")
		return
	end
	CS.iniciar(zona)
end)
