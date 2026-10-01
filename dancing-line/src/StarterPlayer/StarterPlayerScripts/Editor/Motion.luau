--[[
	Motion
	Grabar fotogramas clave desde el editor (E3), como en GD: "Posar"
	recuerda donde esta la seleccion; se mueve y gira con las herramientas
	de siempre; "Guardar clave" la devuelve a su sitio y crea un trigger
	`key` en el segundo del cursor con ese desplazamiento y ese giro (ver
	Stage). Una clave mueve a todo el GRUPO igual: si las piezas no tienen
	grupo, se les da uno libre; si se movieron distinto, manda la primera.

	Parte del editor (ver Editor/init.luau).
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Config = require(Modules:WaitForChild("Config"))
local Groups = require(Modules:WaitForChild("Groups"))

local Catalog = require(script.Parent:WaitForChild("Catalog"))
local Timeline = require(script.Parent:WaitForChild("Timeline"))
local Selection = require(script.Parent:WaitForChild("Selection"))
local History = require(script.Parent:WaitForChild("History"))
local themed = Catalog.themed
local neutral = Timeline.neutral
local pivotOf = Selection.pivotOf
local refreshHighlights = Selection.refreshHighlights
local selectedList = Selection.selectedList
local setPivot = Selection.setPivot
local snapshot = History.snapshot

local Motion = {}

-- El estado del editor abierto (nil si esta cerrado); lo pone init.
local S = nil
function Motion.bind(state)
	S = state
end

-- Un grupo que nadie usa todavia (el siguiente al mas alto).
local function freeGroup()
	local highest = 0
	for _, obj in ipairs(S.scene:GetDescendants()) do
		if obj:IsA("BasePart") or obj:IsA("Model") then
			for _, g in ipairs(Groups.of(obj)) do
				highest = math.max(highest, g)
			end
			local target = tonumber(obj:GetAttribute("Target"))
			if target then
				highest = math.max(highest, target)
			end
		end
	end
	return math.min(highest + 1, Groups.MAX_ID)
end

-- El grupo comun de la lista: el principal de la primera si todas lo
-- tienen; si no, uno libre que se les pone a todas (como principal o como
-- extra si ya tenian otro).
local function groupFor(list)
	local first = list[1]:GetAttribute("Group")
	if first then
		local shared = true
		for _, obj in ipairs(list) do
			if not Groups.has(obj, first) then
				shared = false
			end
		end
		if shared then
			return first
		end
	end
	local g = freeGroup()
	for _, obj in ipairs(list) do
		if obj:GetAttribute("Group") == nil then
			obj:SetAttribute("Group", g)
		else
			local extra = Groups.clean(obj:GetAttribute("Groups"), obj:GetAttribute("Group"))
			table.insert(extra, g)
			obj:SetAttribute("Groups", Groups.format(Groups.clean(extra, obj:GetAttribute("Group"))))
		end
	end
	return g
end

-- Empieza a posar: recuerda donde esta cada pieza elegida.
local function poseStart()
	local list = selectedList()
	if #list == 0 then
		return false
	end
	-- Desde la pose base (no la animada): las claves son respecto a ella.
	neutral()
	local pose = {}
	for _, obj in ipairs(list) do
		table.insert(pose, { obj = obj, pivot = pivotOf(obj) })
	end
	S.pose = pose
	return true
end

local function posing()
	return S.pose ~= nil
end

local function poseCancel()
	local pose = S.pose
	S.pose = nil
	if not pose then
		return
	end
	snapshot((function()
		local list = {}
		for _, p in ipairs(pose) do
			if p.obj.Parent then
				table.insert(list, p.obj)
			end
		end
		return list
	end)())
	for _, p in ipairs(pose) do
		if p.obj.Parent then
			setPivot(p.obj, p.pivot)
		end
	end
end

--[[
	Guarda la clave: devuelve las piezas a donde estaban al posar y crea el
	trigger key (en el segundo del cursor, viajando `duration` segundos).
	Devuelve el trigger, o nil y el motivo.
]]
local function poseSave(duration)
	local pose = S.pose
	if not pose then
		return nil, "primero Posar"
	end
	local alive = {}
	for _, p in ipairs(pose) do
		if p.obj.Parent then
			table.insert(alive, p)
		end
	end
	if #alive == 0 then
		S.pose = nil
		return nil, "las piezas ya no estan"
	end
	local list = {}
	for _, p in ipairs(alive) do
		table.insert(list, p.obj)
	end
	snapshot(list)
	neutral()
	local first = alive[1]
	local now = pivotOf(first.obj)
	local before = first.pivot
	local move = now.Position - before.Position
	-- El giro que se le dio, en grados XYZ del mundo (como Stage.angles).
	local turn = (now - now.Position) * (before - before.Position):Inverse()
	local rx, ry, rz = turn:ToEulerAnglesXYZ()
	local degrees = Vector3.new(math.deg(rx), math.deg(ry), math.deg(rz))
	for _, p in ipairs(alive) do
		setPivot(p.obj, p.pivot)
	end
	S.pose = nil

	local group = groupFor(list)
	local theme = S.theme or themed(Config.defaultTheme)
	local trigger = Instance.new("Part")
	trigger.Name = "Clave"
	trigger.Shape = Enum.PartType.Ball
	trigger.Size = Vector3.new(3, 3, 3)
	trigger.Material = Enum.Material.Neon
	trigger.Color = theme.trail or Config.colors.trail
	trigger.Transparency = 0.35
	trigger.Anchored = true
	trigger.CanCollide = false
	trigger.CFrame = CFrame.new(before.Position + Vector3.new(0, 6, 0))
	trigger:SetAttribute("Target", group)
	trigger:SetAttribute("Anim", "key")
	trigger:SetAttribute("At", math.floor(S.time * 100 + 0.5) / 100)
	trigger:SetAttribute("Duration", math.max(duration or 1, 0.05))
	trigger:SetAttribute("Easing", "inout")
	trigger:SetAttribute("Move", move)
	trigger:SetAttribute("Turn", degrees)
	trigger.Parent = S.scene
	S.selected = { [trigger] = true }
	refreshHighlights()
	S.stageDirty = true
	return trigger
end

Motion.freeGroup = freeGroup
Motion.poseStart = poseStart
Motion.poseSave = poseSave
Motion.poseCancel = poseCancel
Motion.posing = posing

return Motion
