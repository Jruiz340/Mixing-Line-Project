--[[
	EditorStore
	Donde viven los datos de los niveles del editor en el servidor: el
	DataStore y su cache de la sesion. Lo comparten EditorService (guardar,
	cargar, oficiales) y ProgressService (juzgar una corrida de un nivel del
	editor que aun no es oficial, y marcarlo verificado), para que los dos
	vean la misma copia.

	Verificar (E5): cuando el autor completa su nivel y el servidor acepta
	la corrida, meta.verifiedAt = meta.updated. Guardar cambios pone otro
	updated, asi que un nivel editado queda sin verificar hasta volver a
	completarlo (LevelData.isVerified). Solo un nivel verificado se hace
	oficial.

	Clave: DancingLine_EditorLevels_v1  L_<id> -> datos del nivel
]]

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local LevelData = require(Modules:WaitForChild("LevelData"))

local EditorStore = {}

-- Los ids de los niveles del editor: "e<userId>_<guid>".
EditorStore.ID_PATTERN = "^e%d+_%w+$"

local levelStore = DataStoreService:GetDataStore("DancingLine_EditorLevels_v1")
EditorStore.store = levelStore

-- Cache de niveles cargados en esta sesion (por id).
local levels = {}

function EditorStore.isEditorId(id)
	return typeof(id) == "string" and id:match(EditorStore.ID_PATTERN) ~= nil
end

function EditorStore.load(id)
	if levels[id] then
		return levels[id]
	end
	if not EditorStore.isEditorId(id) then
		return nil
	end
	local ok, data = pcall(function()
		return levelStore:GetAsync("L_" .. id)
	end)
	if ok and typeof(data) == "table" then
		local clean = LevelData.sanitize(data)
		if clean then
			levels[id] = clean
			return clean
		end
	end
	return nil
end

function EditorStore.save(id, data)
	levels[id] = data
	local ok, err = pcall(function()
		levelStore:SetAsync("L_" .. id, data)
	end)
	if not ok then
		warn("No se pudo guardar el nivel " .. id .. ": " .. tostring(err))
	end
	return ok
end

-- Olvida un nivel de la cache (al borrarlo).
function EditorStore.forget(id)
	levels[id] = nil
end

--[[
	El autor (userId) completo el nivel: queda verificado en su guardado
	actual. Devuelve true si cambio algo. No hace nada si quien juega no es
	el autor o si ya estaba verificado.

	Ademas se apunta lo que tardo (`length`: es lo que dura el nivel, para el
	porcentaje del HUD y del record) y con que toques (`solution`: la prueba
	de que se puede pasar). Los dos los ha comprobado ya el juez repitiendo la
	corrida; ningun cliente los escribe.
]]
function EditorStore.verify(id, userId, length, taps)
	local data = EditorStore.load(id)
	if not data or not data.meta.author or data.meta.author.userId ~= userId then
		return false
	end
	if LevelData.isVerified(data) then
		return false
	end
	data.meta.verifiedAt = data.meta.updated
	if typeof(length) == "number" and length == length and length > 0 then
		data.meta.length = math.floor(length * 100 + 0.5) / 100
	end
	data.meta.solution = LevelData.cleanSolution(taps)
	return EditorStore.save(id, data)
end

return EditorStore
