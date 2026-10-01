--[[
	History
	Deshacer y rehacer: fotos de los datos del escenario, siempre desde la
	pose base (lo animado por la linea de tiempo no se guarda).

	Parte del editor (ver Editor/init.luau).
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local LevelData = require(Modules:WaitForChild("LevelData"))

local Scene = require(script.Parent:WaitForChild("Scene"))
local Timeline = require(script.Parent:WaitForChild("Timeline"))
local Selection = require(script.Parent:WaitForChild("Selection"))
local rebuildScene = Scene.rebuildScene
local neutral = Timeline.neutral
local refreshHighlights = Selection.refreshHighlights

local History = {}

-- El estado del editor abierto (nil si esta cerrado); lo pone init.
local S = nil
function History.bind(state)
	S = state
end

----------------------------------------------------------------------
-- Historial (deshacer / rehacer): fotos de los datos
----------------------------------------------------------------------

-- Siempre desde la pose base: lo animado por la linea de tiempo no se guarda.
local function serialize()
	neutral()
	return LevelData.objectsFromModel(S.scene)
end

local function snapshot()
	table.insert(S.undo, serialize())
	if #S.undo > 60 then
		table.remove(S.undo, 1)
	end
	S.redo = {}
	S.dirty = true
end

local function restore(objects)
	S.data.objects = objects
	rebuildScene()
	refreshHighlights()
end

local function undo()
	if #S.undo == 0 then
		return
	end
	table.insert(S.redo, serialize())
	restore(table.remove(S.undo))
	S.dirty = true
end

local function redo()
	if #S.redo == 0 then
		return
	end
	table.insert(S.undo, serialize())
	restore(table.remove(S.redo))
	S.dirty = true
end

History.serialize = serialize
History.snapshot = snapshot
History.restore = restore
History.undo = undo
History.redo = redo

return History
