--[[
	CommunityLevels
	Niveles hechos por jugadores. Un nivel de la comunidad es exactamente la
	misma tabla que uno de la carpeta Levels; lo unico que cambia es de donde
	sale. Por eso el juego no necesita saber la diferencia.

	Este modulo es la frontera: todo lo que entra viene de un cliente y no se
	puede creer nada. Se revisa, se recorta a rangos sanos y se vuelve a
	construir desde cero antes de guardarlo.
]]

local DataStoreService = game:GetService("DataStoreService")
local TextService = game:GetService("TextService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Chart = require(Modules:WaitForChild("Chart"))
local Theme = require(Modules:WaitForChild("Theme"))

local levelStore = DataStoreService:GetDataStore("DancingLine_Community_v1")

local CommunityLevels = {}

-- Limites. El de giros no es paranoia: PathBuilder crea partes por cada giro,
-- asi que un nivel con cien mil giros congelaria a quien lo abra.
local MAX_TURNS = 1500
local MAX_NAME = 40
local MIN_BPM, MAX_BPM = 30, 400
local MIN_STUDS_PER_BEAT, MAX_STUDS_PER_BEAT = 1, 60
local MAX_SONG_SECONDS = 900
local CODE_LENGTH = 6

-- Sin O, 0, I ni 1: el codigo se dicta en voz alta y se escribe a mano.
local ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"

local cache = {}

local function trim(text)
	return (text:gsub("%s+", " "):gsub("^%s*(.-)%s*$", "%1"))
end

local function isFiniteNumber(value)
	-- value ~= value descarta NaN, que pasa por el remoto sin chistar.
	return typeof(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

--[[
	Devuelve una tabla de nivel NUEVA, construida campo por campo, o nil y el
	motivo. Nunca se guarda la tabla que mando el cliente: podria traer
	campos de mas, huecos en el arreglo o valores que revientan la geometria.
]]
local function sanitize(data)
	if typeof(data) ~= "table" then
		return nil, "datos invalidos"
	end

	if typeof(data.name) ~= "string" then
		return nil, "falta el nombre"
	end
	local name = trim(data.name)
	if #name == 0 or #name > MAX_NAME then
		return nil, string.format("el nombre debe tener entre 1 y %d caracteres", MAX_NAME)
	end

	if typeof(data.audioId) ~= "string" then
		return nil, "falta el audio"
	end
	local assetId = data.audioId:match("^rbxassetid://(%d+)$")
	if not assetId then
		return nil, "el audio debe verse como rbxassetid://123456"
	end

	local bpm = data.bpm
	if not isFiniteNumber(bpm) or bpm < MIN_BPM or bpm > MAX_BPM then
		return nil, string.format("el bpm debe estar entre %d y %d", MIN_BPM, MAX_BPM)
	end

	local offset = data.firstBeatOffset or 0
	if not isFiniteNumber(offset) or offset < 0 or offset > MAX_SONG_SECONDS then
		return nil, "el desfase del primer beat esta fuera de rango"
	end

	local studsPerBeat = data.studsPerBeat
	if not isFiniteNumber(studsPerBeat)
		or studsPerBeat < MIN_STUDS_PER_BEAT
		or studsPerBeat > MAX_STUDS_PER_BEAT then
		return nil, string.format(
			"los studs por beat deben estar entre %d y %d",
			MIN_STUDS_PER_BEAT, MAX_STUDS_PER_BEAT
		)
	end

	if typeof(data.turns) ~= "table" then
		return nil, "faltan los giros"
	end
	local count = #data.turns
	if count < 1 or count > MAX_TURNS then
		return nil, string.format("un nivel debe tener entre 1 y %d giros", MAX_TURNS)
	end

	local turns = table.create(count)
	local previous = 0
	for i = 1, count do
		local t = data.turns[i]
		if not isFiniteNumber(t) or t <= previous or t > MAX_SONG_SECONDS then
			return nil, "los giros deben ir en orden y dentro de la duracion de la cancion"
		end
		turns[i] = t
		previous = t
	end

	-- El tema viaja como nombre y se compara contra la lista conocida. Si no
	-- esta, se cae al de por defecto: nunca se guardan colores sueltos que
	-- mando un cliente.
	local theme = Theme.exists(data.theme) and data.theme or nil

	return {
		name = name,
		audioId = "rbxassetid://" .. assetId,
		bpm = bpm,
		firstBeatOffset = offset,
		studsPerBeat = studsPerBeat,
		theme = theme,
		turns = turns,
	}
end

--[[
	El nombre lo escribio una persona y lo van a ver otras, asi que pasa por
	el filtro de Roblox. Si el filtro falla no se publica: es preferible
	perder una publicacion que mostrar texto sin revisar.
]]
local function filterName(name, authorUserId)
	local ok, result = pcall(function()
		return TextService:FilterStringAsync(name, authorUserId, Enum.TextFilterContext.PublicChat)
	end)
	if not ok then
		return nil
	end

	local readable, display = pcall(function()
		return result:GetNonChatStringForBroadcastAsync()
	end)
	if not readable or typeof(display) ~= "string" or #display == 0 then
		return nil
	end

	return display
end

local function newCode()
	local out = table.create(CODE_LENGTH)
	for i = 1, CODE_LENGTH do
		local pick = math.random(#ALPHABET)
		out[i] = ALPHABET:sub(pick, pick)
	end
	return table.concat(out)
end

--[[
	Guarda el nivel bajo un codigo libre y devuelve ese codigo.
	La transformacion de UpdateAsync devuelve nil si el codigo ya existia,
	lo que cancela la escritura: asi dos publicaciones simultaneas no pueden
	pisarse aunque caigan en el mismo codigo.
]]
function CommunityLevels.publish(player, data)
	local level, problem = sanitize(data)
	if not level then
		return nil, problem
	end

	local safeName = filterName(level.name, player.UserId)
	if not safeName then
		return nil, "no se pudo revisar el nombre, intenta con otro"
	end
	level.name = safeName

	local record = {
		level = level,
		authorId = player.UserId,
		authorName = player.DisplayName,
		published = os.time(),
	}

	for _ = 1, 5 do
		local code = newCode()
		local taken = false

		local ok, err = pcall(function()
			levelStore:UpdateAsync(code, function(existing)
				if existing then
					taken = true
					return nil
				end
				return record
			end)
		end)

		if not ok then
			return nil, "no se pudo guardar: " .. tostring(err)
		end

		if not taken then
			cache[code] = record
			Chart.register(code, level)
			return code
		end
	end

	return nil, "no se pudo generar un codigo libre, intenta de nuevo"
end

-- Devuelve la tabla de nivel de un codigo, o nil. Deja el nivel registrado en
-- Chart para que el resto del servidor lo trate como cualquier otro.
function CommunityLevels.get(code)
	if typeof(code) ~= "string" then
		return nil
	end

	local record = cache[code]
	if record == nil then
		local ok, stored = pcall(function()
			return levelStore:GetAsync(code)
		end)
		if not ok then
			return nil
		end
		-- false marca "ya pregunte y no existe", para no repetir el viaje.
		record = stored or false
		cache[code] = record
	end

	if not record or typeof(record.level) ~= "table" then
		return nil
	end

	Chart.register(code, record.level)
	return record.level, record.authorName
end

return CommunityLevels
