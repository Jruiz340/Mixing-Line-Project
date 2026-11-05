--[[
	OwnerService — lo que SOLO puede hacer el dueño (06/11/2026).

	  - MAPEOS: el dueño mapea un nivel en un camino plano infinito (MapTool,
	    en el cliente: toca con la canción y se apuntan los segundos de cada
	    giro y sus marcas) y lo GUARDA aquí, en el DataStore
	    MixingLine_Mapeos_v1 (una entrada por mapeo y una lista "_lista").
	    Claude lo lee desde Studio (tools/levels/studio/leer_mapeo.luau) y
	    hace el nivel entero con el kit a partir de esos giros.
	  - EXPULSAR: el panel del dueño (OwnerPanel) puede sacar a un jugador
	    del servidor.

	Todo comprueba en el servidor que quien lo pide es el dueño
	(EditorAccess.isOwner): un cliente que se lo invente no consigue nada.
]]

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local EditorAccess = require(Modules:WaitForChild("EditorAccess"))
local Remotes = Modules:WaitForChild("Remotes")

local function remote(name, class)
	local found = Remotes:FindFirstChild(name)
	if found then
		return found
	end
	local made = Instance.new(class)
	made.Name = name
	made.Parent = Remotes
	return made
end

local mapSave = remote("MapSave", "RemoteFunction")
local mapList = remote("MapList", "RemoteFunction")
local adminKick = remote("AdminKick", "RemoteEvent")

local store = DataStoreService:GetDataStore("MixingLine_Mapeos_v1")

local function isOwner(player)
	return player and EditorAccess.isOwner(player.UserId)
end

-- Un nombre seguro para la clave (letras, números, guiones; máx. 40).
local function keyOf(name)
	local clean = string.gsub(tostring(name or ""), "[^%w%-_ ]", "")
	clean = string.gsub(clean, "%s+", "_")
	clean = string.sub(clean, 1, 40)
	if clean == "" then
		clean = "mapeo_" .. os.time()
	end
	return clean
end

local function numbers(list, cap)
	local out = {}
	if typeof(list) ~= "table" then
		return out
	end
	for _, v in ipairs(list) do
		if typeof(v) == "number" and v == v and v >= 0 and v < 3600 then
			table.insert(out, math.floor(v * 1000 + 0.5) / 1000)
		end
		if #out >= cap then
			break
		end
	end
	table.sort(out)
	return out
end

mapSave.OnServerInvoke = function(player, data)
	if not isOwner(player) or typeof(data) ~= "table" then
		return { ok = false, error = "no permitido" }
	end
	local marks = {}
	if typeof(data.marks) == "table" then
		for _, m in ipairs(data.marks) do
			if typeof(m) == "table" and typeof(m.t) == "number" and typeof(m.kind) == "string" and #marks < 400 then
				table.insert(marks, { t = math.floor(m.t * 1000 + 0.5) / 1000, kind = string.sub(m.kind, 1, 16) })
			end
		end
	end
	local entry = {
		name = string.sub(tostring(data.name or ""), 1, 60),
		audioId = string.sub(tostring(data.audioId or ""), 1, 40),
		songName = string.sub(tostring(data.songName or ""), 1, 60),
		speed = typeof(data.speed) == "number" and data.speed or 30,
		length = typeof(data.length) == "number" and data.length or 0,
		taps = numbers(data.taps, 4000),
		marks = marks,
		savedAt = os.time(),
		by = player.UserId,
	}
	local key = keyOf(entry.name)
	local ok, err = pcall(function()
		store:SetAsync(key, HttpService:JSONEncode(entry))
		store:UpdateAsync("_lista", function(old)
			local list = typeof(old) == "table" and old or {}
			local found = false
			for _, it in ipairs(list) do
				if it.key == key then
					it.savedAt, it.taps = entry.savedAt, #entry.taps
					found = true
				end
			end
			if not found then
				table.insert(list, { key = key, name = entry.name, savedAt = entry.savedAt, taps = #entry.taps })
			end
			return list
		end)
	end)
	if not ok then
		return { ok = false, error = tostring(err) }
	end
	return { ok = true, key = key, json = HttpService:JSONEncode(entry) }
end

mapList.OnServerInvoke = function(player)
	if not isOwner(player) then
		return {}
	end
	local ok, list = pcall(function()
		return store:GetAsync("_lista")
	end)
	return (ok and typeof(list) == "table") and list or {}
end

adminKick.OnServerEvent:Connect(function(player, userId)
	if not isOwner(player) or typeof(userId) ~= "number" then
		return
	end
	local target = Players:GetPlayerByUserId(userId)
	if target and target ~= player then
		target:Kick("El dueño del juego te sacó del servidor.")
	end
end)
