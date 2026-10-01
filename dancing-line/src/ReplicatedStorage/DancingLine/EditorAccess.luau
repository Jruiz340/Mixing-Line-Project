--[[
	EditorAccess
	Quien puede usar el editor de niveles y con que limites. Lo preguntan
	el cliente (para mostrar la pestana y los botones) y el servidor (para
	decir que si o que no de verdad: la interfaz solo esconde).

	  dueno     las cuentas de Config.editors: editan siempre, sin topes de
	            jugador, y son las unicas que marcan niveles OFICIALES
	  jugador   cualquiera, solo si Config.editorOpen = true; con los topes
	            de Config.playerEditorLimits

	Abrir el editor a todos es cambiar Config.editorOpen, nada mas.
]]

local Config = require(script.Parent.Config)
local LevelData = require(script.Parent.LevelData)

local EditorAccess = {}

-- Los de un dueno: los del formato (LevelData), sin esperas.
local OWNER = {
	levels = 500,
	objects = LevelData.MAX_OBJECTS,
	parts = LevelData.MAX_PARTS,
	saveCooldown = 0,
}

function EditorAccess.isOwner(userId)
	return Config.editors[userId] == true
end

function EditorAccess.canEdit(userId)
	return EditorAccess.isOwner(userId) or Config.editorOpen == true
end

-- Solo un dueno marca oficiales: lo oficial es lo que juega todo el mundo.
function EditorAccess.canMarkOfficial(userId)
	return EditorAccess.isOwner(userId)
end

function EditorAccess.limits(userId)
	if EditorAccess.isOwner(userId) then
		return OWNER
	end
	local limits = Config.playerEditorLimits or {}
	return {
		levels = limits.levels or 20,
		objects = math.min(limits.objects or 1500, LevelData.MAX_OBJECTS),
		parts = math.min(limits.parts or 3000, LevelData.MAX_PARTS),
		saveCooldown = limits.saveCooldown or 8,
	}
end

-- Cuantas piezas tiene un nivel (un prefab cuenta una, como en sanitize).
function EditorAccess.count(data)
	local objects, parts = 0, 0
	for _, obj in ipairs(data.objects or {}) do
		objects += 1
		if obj.t == "model" then
			parts += #(obj.parts or {})
		else
			parts += 1
		end
	end
	return objects, parts
end

--[[
	Si esta cuenta puede guardar este nivel (ya pasado por sanitize).
	levelCount: cuantos niveles tiene ya; isNew: si este seria uno mas.
	Devuelve true, o false y el motivo para mostrarlo.
]]
function EditorAccess.check(userId, data, levelCount, isNew)
	if not EditorAccess.canEdit(userId) then
		return false, "sin permiso"
	end
	local limits = EditorAccess.limits(userId)
	if isNew and (levelCount or 0) >= limits.levels then
		return false, string.format("llegaste al máximo de %d niveles: borra uno para crear otro", limits.levels)
	end
	local objects, parts = EditorAccess.count(data)
	if objects > limits.objects then
		return false, string.format("demasiadas piezas: %d de %d", objects, limits.objects)
	end
	if parts > limits.parts then
		return false, string.format("demasiadas partes: %d de %d", parts, limits.parts)
	end
	return true
end

return EditorAccess
