--[[
	Layers
	Capas del editor (E2): ocultar, aislar y bloquear piezas mientras se
	trabaja. Son de la SESION, no del nivel: no se guardan ni las ve quien
	juega.

	  ocultar   la pieza no se ve (LocalTransparencyModifier, que solo
	            existe en esta pantalla) y no se puede tocar
	  aislar    se oculta todo menos lo elegido
	  bloquear  se ve, pero los clics la atraviesan y no se elige

	"No se puede tocar" es CanQuery = false: el raycast del editor la
	ignora. Ni LocalTransparencyModifier ni CanQuery viajan a los datos
	(LevelData no los lee).

	El estado se guarda por id (History.idOf), no por instancia: deshacer
	reconstruye las piezas y History llama a S.reapplyLayers para que
	vuelvan como estaban.

	Parte del editor (ver Editor/init.luau).
]]

local Common = require(script.Parent:WaitForChild("Common"))
local Selection = require(script.Parent:WaitForChild("Selection"))
local History = require(script.Parent:WaitForChild("History"))
local EDITOR_ID = Common.EDITOR_ID
local clearSelection = Selection.clearSelection
local partsOf = Selection.partsOf
local selectedList = Selection.selectedList
local idOf = History.idOf

local Layers = {}

-- El estado del editor abierto (nil si esta cerrado); lo pone init.
local S = nil
function Layers.bind(state)
	S = state
end

local function sets()
	S.hiddenIds = S.hiddenIds or {}
	S.lockedIds = S.lockedIds or {}
	return S.hiddenIds, S.lockedIds
end

local function paint(obj, hidden, locked)
	for _, part in ipairs(partsOf(obj)) do
		part.LocalTransparencyModifier = hidden and 1 or 0
		part.CanQuery = not (hidden or locked)
	end
end

-- Pone cada pieza como dice su id (tras deshacer, o al abrir).
local function apply()
	local hidden, locked = sets()
	for _, obj in ipairs(S.scene:GetChildren()) do
		if obj:IsA("BasePart") or obj:IsA("Model") then
			local id = obj:GetAttribute(EDITOR_ID)
			paint(obj, id and hidden[id] or false, id and locked[id] or false)
		end
	end
	if S.onLayersChanged then
		S.onLayersChanged()
	end
end

local function count(set)
	local n = 0
	for _ in pairs(set) do
		n += 1
	end
	return n
end

-- Oculta lo elegido (y lo suelta: lo oculto no se elige).
local function hide()
	local hidden = sets()
	local list = selectedList()
	for _, obj in ipairs(list) do
		hidden[idOf(obj)] = true
	end
	clearSelection()
	apply()
	return #list
end

-- Oculta todo menos lo elegido.
local function isolate()
	local hidden = sets()
	local keep = {}
	local list = selectedList()
	if #list == 0 then
		return 0
	end
	for _, obj in ipairs(list) do
		keep[idOf(obj)] = true
	end
	local n = 0
	for _, obj in ipairs(S.scene:GetChildren()) do
		if obj:IsA("BasePart") or obj:IsA("Model") then
			local id = idOf(obj)
			if not keep[id] then
				hidden[id] = true
				n += 1
			end
		end
	end
	apply()
	return n
end

local function showAll()
	S.hiddenIds = {}
	apply()
end

local function lock()
	local _, locked = sets()
	local list = selectedList()
	for _, obj in ipairs(list) do
		locked[idOf(obj)] = true
	end
	clearSelection()
	apply()
	return #list
end

local function unlockAll()
	S.lockedIds = {}
	apply()
end

-- (12/11/2026) Una pieza concreta (el ojo y el candado del Esquema).
local function release(obj)
	if S.selected and S.selected[obj] then
		S.selected[obj] = nil
		Selection.refreshHighlights()
		if S.onSelectionChanged then
			S.onSelectionChanged()
		end
	end
end
local function setHidden(obj, on)
	local hidden = sets()
	hidden[idOf(obj)] = on and true or nil
	if on then
		release(obj)
	end
	apply()
end
local function setLocked(obj, on)
	local _, locked = sets()
	locked[idOf(obj)] = on and true or nil
	if on then
		release(obj)
	end
	apply()
end

local function counts()
	local hidden, locked = sets()
	return count(hidden), count(locked)
end

Layers.apply = apply
Layers.hide = hide
Layers.isolate = isolate
Layers.showAll = showAll
Layers.lock = lock
Layers.unlockAll = unlockAll
Layers.counts = counts
Layers.setHidden = setHidden
Layers.setLocked = setLocked

return Layers
