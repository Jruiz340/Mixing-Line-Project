-- Grabar fotogramas clave desde el editor (Editor/Motion).

local Editor = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts"):WaitForChild("Editor")
local Motion = require(Editor:WaitForChild("Motion"))
local History = require(Editor:WaitForChild("History"))
local Selection = require(Editor:WaitForChild("Selection"))
local Timeline = require(Editor:WaitForChild("Timeline"))
local Scene = require(Editor:WaitForChild("Scene"))
local Common = require(Editor:WaitForChild("Common"))
local Stage = require(game:GetService("ReplicatedStorage"):WaitForChild("DancingLine"):WaitForChild("Stage"))

local function newState()
	local S = {
		scene = Instance.new("Model"),
		grid = Instance.new("Folder"),
		selected = {},
		boxes = {},
		undo = {},
		redo = {},
		time = 7,
		step = 2,
		data = { meta = { bpm = 120 }, turns = {}, objects = {} },
	}
	Motion.bind(S)
	History.bind(S)
	Selection.bind(S)
	Timeline.bind(S)
	Scene.bind(S)
	Common.bind(S)
	return S
end

local function block(S, name, x)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = Vector3.new(2, 2, 2)
	p.CFrame = CFrame.new(x, 1, 0)
	p.Parent = S.scene
	return p
end

local function triggerOf(S)
	for _, obj in ipairs(S.scene:GetChildren()) do
		if obj:GetAttribute("Anim") == "key" then
			return obj
		end
	end
	return nil
end

return function(t)
	t.test("posar, mover y guardar: la pieza vuelve y nace la clave", function()
		local S = newState()
		local a = block(S, "A", 0)
		S.selected = { [a] = true }
		t.ok(Motion.poseStart())
		a.CFrame = CFrame.new(0, 11, 5) * CFrame.Angles(0, math.rad(90), 0)
		local trigger = Motion.poseSave(2)
		t.ok(trigger)
		t.near(a.CFrame.Position, Vector3.new(0, 1, 0), 1e-4, "vuelve a donde estaba")
		t.near(trigger:GetAttribute("Move"), Vector3.new(0, 10, 5))
		t.near(trigger:GetAttribute("Turn").Y, 90, 1e-3)
		t.eq(trigger:GetAttribute("At"), 7, "en el segundo del cursor")
		t.eq(trigger:GetAttribute("Duration"), 2)
		t.ok(a:GetAttribute("Group") ~= nil, "la pieza recibio un grupo")
		t.eq(trigger:GetAttribute("Target"), a:GetAttribute("Group"))
	end)

	t.test("la clave grabada lleva la pieza a la pose posada", function()
		local S = newState()
		local a = block(S, "A", 0)
		S.selected = { [a] = true }
		Motion.poseStart()
		a.CFrame = CFrame.new(6, 1, 0)
		Motion.poseSave(1)
		local stage = Stage.attach(S.scene)
		Stage.update(stage, 20, nil)
		t.near(a.CFrame.Position, Vector3.new(6, 1, 0))
		Stage.update(stage, 0, nil)
		t.near(a.CFrame.Position, Vector3.new(0, 1, 0))
	end)

	t.test("con grupo comun usa ese; sin el, uno libre para todas", function()
		local S = newState()
		local a = block(S, "A", 0)
		local b = block(S, "B", 5)
		a:SetAttribute("Group", 4)
		b:SetAttribute("Group", 4)
		S.selected = { [a] = true, [b] = true }
		Motion.poseStart()
		Motion.poseSave(1)
		t.eq(triggerOf(S):GetAttribute("Target"), 4)

		local S2 = newState()
		local c = block(S2, "C", 0)
		local d = block(S2, "D", 5)
		c:SetAttribute("Group", 9)
		S2.selected = { [c] = true, [d] = true }
		Motion.poseStart()
		Motion.poseSave(1)
		local g = triggerOf(S2):GetAttribute("Target")
		t.eq(g, 10, "uno libre: el siguiente al mas alto")
		t.eq(c:GetAttribute("Group"), 9, "el principal no cambia")
		t.eq(c:GetAttribute("Groups"), "10", "el nuevo va como extra")
		t.eq(d:GetAttribute("Group"), 10)
	end)

	t.test("guardar sin posar no hace nada; cancelar devuelve las piezas", function()
		local S = newState()
		local a = block(S, "A", 0)
		t.no(Motion.poseSave(1))
		S.selected = { [a] = true }
		Motion.poseStart()
		a.CFrame = CFrame.new(9, 9, 9)
		Motion.poseCancel()
		t.near(a.CFrame.Position, Vector3.new(0, 1, 0))
		t.no(Motion.posing())
	end)
end
