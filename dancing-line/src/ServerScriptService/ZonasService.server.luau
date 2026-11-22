--[[
	ZonasService (21/11/2026): QUIÉN ENTRA A LAS ZONAS DE LOS ANIMALES.

	El dueño: "verificar que las paredes invisibles no permitan a los
	jugadores entrar a las zonas de cada bioma sin la autorización, que será
	a futuro al completar niveles, solo por las puertas. Además que no puedan
	saltar la pared ni nada".

	1) A cada jugador le pone el atributo "ZonasAbiertas" (ver
	   Lobby.zonasAbiertas): "*" para el dueño (Config.editors); para los
	   demás, las zonas de Lobby.ZONE_UNLOCK que ya tenga (hoy ninguna: la
	   tabla está vacía hasta que el dueño diga qué nivel abre cada zona).
	   Con eso el cliente abre o no las puertas (LobbyGates).
	2) EL VIGILANTE: dos veces por segundo mira dónde está cada uno. Si
	   alguien está dentro de una zona que no tiene abierta (un truco, un
	   salto raro, un fallo de choque), vuelve al último sitio permitido en
	   el que estuvo (o, si no hay, delante de la puerta de esa zona, del
	   lado del parque). Así, aunque se colara, no puede quedarse dentro.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))
local Config = require(Modules:WaitForChild("Config"))

local Zonas = {}

-- Las zonas que tiene abiertas un jugador, como texto para el atributo.
function Zonas.texto(player)
	if Config.editors[player.UserId] then
		return "*"
	end
	-- A FUTURO: aquí se mirará el progreso (el nivel de Lobby.ZONE_UNLOCK
	-- completado). Hoy no hay ninguna zona abierta para los jugadores.
	local list = {}
	for _, b in ipairs(Lobby.BIOMES) do
		if Lobby.ZONE_UNLOCK[b.id] and player:GetAttribute("ZonaAbierta_" .. b.id) then
			table.insert(list, b.id)
		end
	end
	return table.concat(list, ",")
end

function Zonas.refrescar(player)
	player:SetAttribute("ZonasAbiertas", Zonas.texto(player))
end

-- ¿Está bien este jugador en este punto? (true en el parque, fuera del
-- lobby o dentro de una zona que tiene abierta)
function Zonas.permitido(player, p)
	-- lejos del lobby (niveles, el editor...): no es asunto de las zonas
	if math.abs(p.Y - Lobby.ORIGIN.Y) > 400 then
		return true, nil
	end
	local b = Lobby.zonaDelPunto(p)
	if not b then
		return true, nil
	end
	return Lobby.puedeEntrarZona(Lobby.zonasAbiertas(player), b.id), b
end

-- Delante de la puerta de la zona, del lado del parque (z del marco = parque).
function Zonas.puntoSeguro(id)
	return Lobby.gateFrame(id) * CFrame.new(0, 3.5, 14)
end

local ultimoBueno = {}

Players.PlayerAdded:Connect(Zonas.refrescar)
for _, p in ipairs(Players:GetPlayers()) do
	Zonas.refrescar(p)
end
Players.PlayerRemoving:Connect(function(player)
	ultimoBueno[player] = nil
end)

task.spawn(function()
	while true do
		task.wait(0.5)
		for _, player in ipairs(Players:GetPlayers()) do
			local ch = player.Character
			local root = ch and ch:FindFirstChild("HumanoidRootPart")
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			if root and hum and hum.Health > 0 then
				local ok, b = Zonas.permitido(player, root.Position)
				if ok then
					-- (solo si está cerca del lobby y pisando algo)
					local cerca = ((root.Position - Lobby.ORIGIN) * Vector3.new(1, 0, 1)).Magnitude < Lobby.GROUND_RADIUS
					if cerca and hum.FloorMaterial ~= Enum.Material.Air then
						ultimoBueno[player] = root.CFrame
					end
				elseif b then
					local destino = ultimoBueno[player]
					if not destino or not Zonas.permitido(player, destino.Position) then
						destino = Zonas.puntoSeguro(b.id)
					end
					root.AssemblyLinearVelocity = Vector3.zero
					ch:PivotTo(destino + Vector3.new(0, 0.5, 0))
				end
			end
		end
	end
end)

