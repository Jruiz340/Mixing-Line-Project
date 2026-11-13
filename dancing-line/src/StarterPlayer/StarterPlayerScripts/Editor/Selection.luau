--[[
	Selection
	La unidad de seleccion (una parte suelta o un Model del escenario), sus
	pivotes, y la seleccion con sus cajas.

	Parte del editor (ver Editor/init.luau).
]]

local Groups = require(game:GetService("ReplicatedStorage"):WaitForChild("DancingLine"):WaitForChild("Groups"))
local Common = require(script.Parent:WaitForChild("Common"))
local EDITOR_ID = Common.EDITOR_ID

local Selection = {}

-- El estado del editor abierto (nil si esta cerrado); lo pone init.
local S = nil
function Selection.bind(state)
	S = state
end

----------------------------------------------------------------------
-- Objetos: la unidad de seleccion es una parte suelta o un Model (grupo)
----------------------------------------------------------------------

local function objectOf(instance)
	local obj = instance
	while obj and obj.Parent ~= S.scene do
		obj = obj.Parent
	end
	return obj
end

local function partsOf(obj)
	if obj:IsA("BasePart") then
		return { obj }
	end
	local list = {}
	for _, d in ipairs(obj:GetDescendants()) do
		if d:IsA("BasePart") then
			table.insert(list, d)
		end
	end
	return list
end

local function pivotOf(obj)
	return obj:IsA("Model") and obj:GetPivot() or obj.CFrame
end

local function setPivot(obj, cf)
	if obj:IsA("Model") then
		obj:PivotTo(cf)
	else
		obj.CFrame = cf
	end
end

----------------------------------------------------------------------
-- Seleccion
----------------------------------------------------------------------

local function refreshHighlights()
	for obj, box in pairs(S.boxes) do
		if not S.selected[obj] or not obj.Parent then
			box:Destroy()
			S.boxes[obj] = nil
		end
	end
	for obj in pairs(S.selected) do
		if obj.Parent and not S.boxes[obj] then
			local box = Instance.new("SelectionBox")
			box.LineThickness = 0.06
			box.Color3 = Color3.fromRGB(110, 232, 255)
			box.SurfaceTransparency = 0.85
			box.SurfaceColor3 = Color3.fromRGB(110, 232, 255)
			box.Adornee = obj
			box.Parent = S.grid
			S.boxes[obj] = box
		end
	end
	if S.onSelectionChanged then
		S.onSelectionChanged()
	end
end

local function selectedList()
	local list = {}
	for obj in pairs(S.selected) do
		if obj.Parent then
			table.insert(list, obj)
		end
	end
	return list
end

local function selectObject(obj, add)
	if not add then
		S.selected = {}
	end
	if obj then
		-- (13/11/2026) la PRIMERA elegida se recuerda: la selección es un
		-- conjunto sin orden, y Rellenar (Editor/Tools) usa la primera de
		-- baldosa
		if not add or not S.firstPicked or not S.selected[S.firstPicked] then
			S.firstPicked = obj
		end
		S.selected[obj] = true
	end
	refreshHighlights()
end

local function clearSelection()
	S.selected = {}
	refreshHighlights()
end

-- Todo lo que pertenece al grupo n (los objetos de arriba del escenario).
-- Si un objeto se puede elegir: lo oculto y lo bloqueado (Layers) no.
local function pickable(obj)
	local id = obj:GetAttribute(EDITOR_ID)
	if not id then
		return true
	end
	return not ((S.hiddenIds and S.hiddenIds[id]) or (S.lockedIds and S.lockedIds[id]))
end

local function selectGroup(n)
	S.selected = {}
	for _, obj in ipairs(S.scene:GetChildren()) do
		if Groups.has(obj, n) and pickable(obj) then
			S.selected[obj] = true
		end
	end
	refreshHighlights()
end

Selection.objectOf = objectOf
Selection.pickable = pickable
Selection.partsOf = partsOf
Selection.pivotOf = pivotOf
Selection.setPivot = setPivot
Selection.refreshHighlights = refreshHighlights
Selection.selectedList = selectedList
Selection.selectObject = selectObject
Selection.clearSelection = clearSelection
Selection.selectGroup = selectGroup

return Selection
