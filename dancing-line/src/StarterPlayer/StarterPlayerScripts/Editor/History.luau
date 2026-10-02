--[[
	History
	Deshacer y rehacer por PASOS. Un paso guarda solo los objetos que una
	accion toco: como estaban antes y como quedaron (en el formato de
	LevelData). Deshacer reconstruye esos objetos, no el nivel entero: con
	miles de piezas, mover una sigue costando una.

	Como se usa: toda accion que cambia el escenario llama primero a
	snapshot(objetos) con lo que va a tocar (sin lista: la seleccion). Lo que
	la accion CREA no hace falta decirlo: al cerrar el paso, todo objeto sin
	id es nuevo. El paso se cierra solo al abrir el siguiente, al deshacer o
	al rehacer; si al cerrarlo nada cambio, no se guarda.

	Cada objeto del escenario lleva un id en el atributo EditorId para
	reconocerlo despues de reconstruirlo. Ese atributo no viaja a los datos
	del nivel (LevelData solo copia los atributos de Stage).

	Siempre desde la pose base: lo animado por la linea de tiempo no se
	guarda (neutral antes de leer).

	Parte del editor (ver Editor/init.luau).
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local LevelData = require(Modules:WaitForChild("LevelData"))

local Common = require(script.Parent:WaitForChild("Common"))
local Scene = require(script.Parent:WaitForChild("Scene"))
local Timeline = require(script.Parent:WaitForChild("Timeline"))
local Selection = require(script.Parent:WaitForChild("Selection"))
local deepCopy = Common.deepCopy
local buildRoute = Scene.buildRoute
local applyFog = Timeline.applyFog
local neutral = Timeline.neutral
local refreshHighlights = Selection.refreshHighlights
local selectedList = Selection.selectedList

local History = {}

-- El estado del editor abierto (nil si esta cerrado); lo pone init.
local S = nil
function History.bind(state)
	S = state
end

-- Cuantos pasos se pueden deshacer.
History.MAX_STEPS = 60
History.ID = Common.EDITOR_ID

local ID = History.ID

----------------------------------------------------------------------
-- Historial (deshacer / rehacer) por pasos
----------------------------------------------------------------------

-- Todo el escenario como datos, desde la pose base (para guardar).
local function serialize()
	neutral()
	return LevelData.objectsFromModel(S.scene)
end

local function sameData(a, b)
	if a == b then
		return true
	end
	if typeof(a) ~= "table" or typeof(b) ~= "table" then
		return false
	end
	for k, v in pairs(a) do
		if not sameData(v, b[k]) then
			return false
		end
	end
	for k in pairs(b) do
		if a[k] == nil then
			return false
		end
	end
	return true
end

local function isObject(inst)
	return inst:IsA("BasePart") or inst:IsA("Model")
end

local function newId()
	S.nextId = (S.nextId or 0) + 1
	return S.nextId
end

--[[
	Los objetos del escenario por id. Los que no tienen id (o lo tienen
	repetido, por ejemplo un clon) reciben uno nuevo; si se pasa `fresh`,
	se anotan ahi (son los que aparecieron desde la ultima vez).
]]
local function index(fresh)
	local byId = {}
	for _, obj in ipairs(S.scene:GetChildren()) do
		if isObject(obj) then
			local id = obj:GetAttribute(ID)
			if typeof(id) ~= "number" or byId[id] then
				id = newId()
				obj:SetAttribute(ID, id)
				if fresh then
					table.insert(fresh, id)
				end
			end
			byId[id] = obj
		end
	end
	return byId
end

local function dataOf(obj)
	return (obj and LevelData.objectToData(obj)) or false
end

-- El ritmo del nivel: los giros y lo que los convierte en ruta (tempo,
-- desfase, studs por beat), y los canales de color. Va junto porque
-- cambiarlos toca el nivel entero; el resto de meta (nombre, tema...) no
-- entra en el historial.
local RHYTHM_META = { "bpm", "firstBeatOffset", "studsPerBeat", "channels", "beats", "freeform" }

--[[
	`spins` (a que lado dobla cada giro) vive al lado de `turns`, no en meta,
	y antes se quedaba fuera del historial: al deshacer volvian los giros
	pero no sus lados, asi que el camino salia distinto del que habia.
]]
local function rhythmOf()
	local r = { turns = deepCopy(S.data.turns), spins = deepCopy(S.data.spins) }
	for _, key in ipairs(RHYTHM_META) do
		r[key] = deepCopy(S.data.meta[key])
	end
	return r
end

local function setRhythm(r)
	S.data.turns = deepCopy(r.turns)
	S.data.spins = deepCopy(r.spins)
	for _, key in ipairs(RHYTHM_META) do
		S.data.meta[key] = deepCopy(r[key])
	end
end

-- Cierra el paso abierto: anota como quedo cada objeto que toco y los que
-- aparecieron. Si nada cambio, el paso no se guarda.
local function close()
	local step = S.openStep
	if not step then
		return
	end
	S.openStep = nil
	neutral()

	local fresh = {}
	local byId = index(fresh)
	for _, id in ipairs(fresh) do
		step.before[id] = false
		table.insert(step.ids, id)
	end

	local changed = {}
	for _, id in ipairs(step.ids) do
		step.after[id] = dataOf(byId[id])
		if not sameData(step.before[id], step.after[id]) then
			table.insert(changed, id)
		end
	end
	step.ids = changed

	local turnsChanged = false
	if step.turns then
		step.turns.after = rhythmOf()
		turnsChanged = not sameData(step.turns.before, step.turns.after)
		if not turnsChanged then
			step.turns = nil
		end
	end

	if #changed == 0 and not turnsChanged then
		return
	end
	table.insert(S.undo, step)
	if #S.undo > History.MAX_STEPS then
		table.remove(S.undo, 1)
	end
end

--[[
	El id de un objeto, dandole uno si aun no tiene. Antes cierra el paso
	abierto: si el objeto se creo en ese paso, cerrarlo lo anota como nuevo
	(y le da su id); darselo a mano antes lo dejaria fuera del historial.
]]
local function idOf(obj)
	local id = obj:GetAttribute(ID)
	if typeof(id) ~= "number" then
		close()
		id = obj:GetAttribute(ID)
		if typeof(id) ~= "number" then
			id = newId()
			obj:SetAttribute(ID, id)
		end
	end
	return id
end

--[[
	Abre un paso: anota como estan `objects` (objetos del escenario; sin
	lista, la seleccion) antes de cambiarlos. withRhythm: la accion tambien
	cambia el ritmo del nivel: giros, tempo, desfase o studs por beat
	(pestana Ritmo, abrir una copia de seguridad).
]]
local function snapshot(objects, withRhythm)
	close()
	neutral()
	index(nil)
	local step = { ids = {}, before = {}, after = {} }
	local seen = {}
	for _, obj in ipairs(objects or selectedList()) do
		if obj.Parent == S.scene and isObject(obj) then
			local id = obj:GetAttribute(ID)
			if not seen[id] then
				seen[id] = true
				step.before[id] = dataOf(obj)
				table.insert(step.ids, id)
			end
		end
	end
	if withRhythm then
		step.turns = { before = rhythmOf() }
	end
	S.openStep = step
	S.redo = {}
	S.dirty = true
end

-- Deja los objetos del paso como estaban en `side` ("before" o "after") y
-- selecciona lo que quedo.
local function apply(step, side)
	neutral()
	local byId = index(nil)
	S.selected = {}
	for _, id in ipairs(step.ids) do
		local live = byId[id]
		if live then
			live:Destroy()
		end
		local data = step[side][id]
		if data then
			local obj = LevelData.buildObject(data, S.scene)
			if obj then
				obj:SetAttribute(ID, id)
				S.selected[obj] = true
			end
		end
	end
	if step.turns then
		setRhythm(step.turns[side])
		buildRoute()
		applyFog()
		if S.onRhythmChanged then
			S.onRhythmChanged()
		end
	end
	-- Instancias nuevas: la linea de tiempo las registra en el proximo frame.
	S.stage = nil
	S.stageDirty = true
	-- Lo reconstruido vuelve oculto o bloqueado si lo estaba (Layers).
	if S.reapplyLayers then
		S.reapplyLayers()
	end
	refreshHighlights()
end

local function undo()
	close()
	local step = table.remove(S.undo)
	if not step then
		return
	end
	apply(step, "before")
	table.insert(S.redo, step)
	S.dirty = true
end

local function redo()
	close()
	local step = table.remove(S.redo)
	if not step then
		return
	end
	apply(step, "after")
	table.insert(S.undo, step)
	S.dirty = true
end

History.serialize = serialize
History.idOf = idOf
History.snapshot = snapshot
History.undo = undo
History.redo = redo

return History
