--[[
	LobbyService
	Arma la plaza (Lobby.build) una vez, y decide cuando cada jugador TIENE
	personaje. La regla: en el lobby eres tu avatar; jugando eres la linea y
	el avatar desaparece de la plaza para los demas. Por eso el avatar no se
	carga solo (CharacterAutoLoads = false, en GameSetup): se carga cuando
	el cliente dice que esta en el lobby, y se destruye cuando dice que va a
	jugar. Al volver reaparece dentro de la sala del mundo del que vino.

	El cliente solo informa donde esta; el servidor es quien mueve el avatar.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))

local Remotes = Modules:WaitForChild("Remotes")
local setPresence = Remotes:WaitForChild("SetPresence")

-- Los niveles oficiales del editor se cargan del DataStore al arrancar;
-- el hub los cuenta en los letreros, asi que espera a que esten.
task.spawn(function()
	if not ReplicatedStorage:GetAttribute("OfficialsLoaded") then
		ReplicatedStorage:GetAttributeChangedSignal("OfficialsLoaded"):Wait()
	end
	Lobby.build(workspace)
end)

-- Donde esta cada jugador: "lobby" o "playing". Sin entrada = todavia no
-- ha dicho nada (esta cargando).
local presence = {}
-- Quitar el avatar a proposito no es morir: no hay que reaparecerlo.
local removingOnPurpose = {}

local RESPAWN_SECONDS = 1.5

local function spawnAt(player, worldId)
	-- Sin plaza todavia no hay donde aparecer.
	if not workspace:FindFirstChild("Lobby") then
		workspace:WaitForChild("Lobby", 30)
	end
	player:LoadCharacter()
	local character = player.Character
	if not character then
		return
	end
	if worldId then
		local root = character:WaitForChild("HumanoidRootPart", 5)
		if root then
			character:PivotTo(Lobby.spawnFrame(worldId))
		end
	end
end

local function removeCharacter(player)
	local character = player.Character
	if character then
		removingOnPurpose[player] = true
		character:Destroy()
		removingOnPurpose[player] = nil
	end
end

-- Caerse de la isla (o cualquier muerte) devuelve al jugador a la plaza,
-- siempre que siga en el lobby.
local function watch(player)
	player.CharacterRemoving:Connect(function()
		if removingOnPurpose[player] then
			return
		end
		task.delay(RESPAWN_SECONDS, function()
			if player.Parent and presence[player] == "lobby" and not player.Character then
				spawnAt(player, nil)
			end
		end)
	end)
end

Players.PlayerAdded:Connect(watch)
for _, player in ipairs(Players:GetPlayers()) do
	watch(player)
end

Players.PlayerRemoving:Connect(function(player)
	presence[player] = nil
	removingOnPurpose[player] = nil
end)

setPresence.OnServerEvent:Connect(function(player, where, worldId)
	if where ~= "lobby" and where ~= "playing" then
		return
	end
	if worldId ~= nil and typeof(worldId) ~= "string" then
		worldId = nil
	end

	local before = presence[player]
	presence[player] = where

	if where == "lobby" then
		if not player.Character or before ~= "lobby" then
			removeCharacter(player)
			spawnAt(player, worldId)
		end
	else
		removeCharacter(player)
	end
end)
