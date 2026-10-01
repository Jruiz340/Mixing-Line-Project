--[[
	CommunityService
	Publica niveles hechos por jugadores y los reparte por codigo.

	La validacion de verdad vive en CommunityLevels; aca esta el cableado de
	los remotos y la lista de niveles que cada jugador se guardo, para que
	los que agrego sigan en su menu la proxima vez que entre.
]]

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CommunityLevels = require(script.Parent:WaitForChild("CommunityLevels"))

local Remotes = ReplicatedStorage:WaitForChild("DancingLine"):WaitForChild("Remotes")
local publishLevel = Remotes:WaitForChild("PublishLevel")
local addCommunityLevel = Remotes:WaitForChild("AddCommunityLevel")
local getCommunityLevels = Remotes:WaitForChild("GetCommunityLevels")

local myLevelsStore = DataStoreService:GetDataStore("DancingLine_MyLevels_v1")

-- Cuantos niveles puede tener guardados un jugador en su menu.
local MAX_SAVED = 50

-- Publicar cuesta una escritura y una revision de texto, asi que se limita
-- el ritmo por jugador en vez de confiar en que el cliente se porte bien.
local PUBLISH_COOLDOWN = 5

local codes = {}
local pending = {}
local lastPublish = {}

local function keyFor(player)
	return "Player_" .. player.UserId
end

local function ensureLoaded(player)
	if codes[player.UserId] then
		return
	end

	if pending[player.UserId] then
		repeat
			task.wait()
		until not pending[player.UserId]
		return
	end

	pending[player.UserId] = true
	local ok, stored = pcall(function()
		return myLevelsStore:GetAsync(keyFor(player))
	end)
	codes[player.UserId] = (ok and stored) or {}
	pending[player.UserId] = nil
end

local function save(player)
	local list = codes[player.UserId]
	if not list then
		return
	end

	local ok, err = pcall(function()
		myLevelsStore:UpdateAsync(keyFor(player), function()
			return list
		end)
	end)
	if not ok then
		warn("No se pudieron guardar los niveles de " .. player.Name .. ": " .. tostring(err))
	end
end

local function remember(player, code)
	ensureLoaded(player)
	local list = codes[player.UserId]

	for _, saved in ipairs(list) do
		if saved == code then
			return true
		end
	end

	if #list >= MAX_SAVED then
		return false
	end

	table.insert(list, code)
	save(player)
	return true
end

Players.PlayerAdded:Connect(ensureLoaded)
Players.PlayerRemoving:Connect(function(player)
	codes[player.UserId] = nil
	pending[player.UserId] = nil
	lastPublish[player.UserId] = nil
end)

publishLevel.OnServerInvoke = function(player, data)
	local now = os.clock()
	local previous = lastPublish[player.UserId]
	if previous and now - previous < PUBLISH_COOLDOWN then
		return { ok = false, error = "espera unos segundos antes de publicar otra vez" }
	end
	lastPublish[player.UserId] = now

	local code, problem = CommunityLevels.publish(player, data)
	if not code then
		return { ok = false, error = problem }
	end

	-- Se guarda en la lista del autor para que no pueda perder su propio
	-- nivel por perder el codigo.
	remember(player, code)

	-- Se devuelve el nivel ya guardado (no el que mando el cliente) para que
	-- el menu lo muestre con el nombre que paso por el filtro.
	return { ok = true, code = code, level = CommunityLevels.get(code) }
end

addCommunityLevel.OnServerInvoke = function(player, code)
	if typeof(code) ~= "string" then
		return { ok = false, error = "codigo invalido" }
	end

	local clean = code:gsub("%s", ""):upper()
	local level, author = CommunityLevels.get(clean)
	if not level then
		return { ok = false, error = "no existe un nivel con ese codigo" }
	end

	if not remember(player, clean) then
		return { ok = false, error = "ya tienes demasiados niveles guardados" }
	end

	return { ok = true, code = clean, level = level, author = author }
end

getCommunityLevels.OnServerInvoke = function(player)
	ensureLoaded(player)

	local out = {}
	for _, code in ipairs(codes[player.UserId]) do
		local level, author = CommunityLevels.get(code)
		if level then
			table.insert(out, { code = code, level = level, author = author })
		end
	end

	return out
end
