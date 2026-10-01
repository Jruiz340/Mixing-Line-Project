-- El gizmo del editor (Editor/Gizmo): lo que hace un arrastre, sin las
-- flechas de verdad (begin / drag / finish se llaman a mano).

local Editor = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts"):WaitForChild("Editor")
local Gizmo = require(Editor:WaitForChild("Gizmo"))
local Arrange = require(Editor:WaitForChild("Arrange"))
local History = require(Editor:WaitForChild("History"))
local Selection = require(Editor:WaitForChild("Selection"))
local Timeline = require(Editor:WaitForChild("Timeline"))
local Scene = require(Editor:WaitForChild("Scene"))
local Common = require(Editor:WaitForChild("Common"))

local function newState()
	local S = {
		scene = Instance.new("Model"),
		grid = Instance.new("Folder"),
		selected = {},
		boxes = {},
		undo = {},
		redo = {},
		time = 0,
		step = 2,
		data = { meta = { bpm = 120 }, turns = { 1, 2 }, objects = {} },
	}
	Gizmo.bind(S)
	Arrange.bind(S)
	History.bind(S)
	Selection.bind(S)
	Timeline.bind(S)
	Scene.bind(S)
	Common.bind(S)
	return S
end

local function block(S, name, at, size)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size or Vector3.new(2, 2, 2)
	p.CFrame = CFrame.new(at)
	p.Parent = S.scene
	S.selected[p] = true
	return p
end

local function at(S, name)
	return S.scene:FindFirstChild(name).CFrame.Position
end

return function(t)
	t.test("mover: a pasos de rejilla, en el eje de la flecha", function()
		local S = newState()
		block(S, "A", Vector3.new(0, 1, 0))
		Gizmo.begin()
		t.ok(S.holdPose, "el escenario se queda en su pose base mientras se arrastra")
		Gizmo.dragMove(Enum.NormalId.Right, 4.7)
		t.near(at(S, "A"), Vector3.new(4, 1, 0), 1e-4, "4.7 studs con rejilla 2 son 4")
		Gizmo.dragMove(Enum.NormalId.Right, 5.2)
		t.near(at(S, "A"), Vector3.new(6, 1, 0), 1e-4, "la distancia cuenta desde que se pulso")
		Gizmo.finish()
		t.no(S.holdPose)
		t.no(S.gizmoDrag)
	end)

	t.test("mover varias piezas juntas y deshacer el arrastre entero", function()
		local S = newState()
		block(S, "A", Vector3.new(0, 1, 0))
		block(S, "B", Vector3.new(10, 1, 0))
		Gizmo.begin()
		Gizmo.dragMove(Enum.NormalId.Top, 2)
		Gizmo.dragMove(Enum.NormalId.Top, 4)
		Gizmo.finish()
		t.near(at(S, "A"), Vector3.new(0, 5, 0))
		t.near(at(S, "B"), Vector3.new(10, 5, 0))
		History.undo()
		t.near(at(S, "A"), Vector3.new(0, 1, 0), 1e-4, "un arrastre es un solo paso")
		t.near(at(S, "B"), Vector3.new(10, 1, 0))
	end)

	t.test("girar: de 15 en 15 grados alrededor del centro de la seleccion", function()
		local S = newState()
		block(S, "A", Vector3.new(-5, 1, 0))
		block(S, "B", Vector3.new(5, 1, 0))
		Gizmo.begin()
		-- 95 grados se quedan en 90.
		Gizmo.dragRotate(Enum.Axis.Y, math.rad(95))
		Gizmo.finish()
		local a, b = at(S, "A"), at(S, "B")
		t.near(Vector3.new(a.X, 0, a.Z), Vector3.new(0, 0, 5), 1e-3, "A dio un cuarto de vuelta")
		t.near(Vector3.new(b.X, 0, b.Z), Vector3.new(0, 0, -5), 1e-3, "B al otro lado")
		t.near(math.abs(S.scene:FindFirstChild("A").CFrame.LookVector.X), 1, 1e-3, "y la pieza tambien giro")
	end)

	t.test("tamano: crece por la cara arrastrada y la contraria no se mueve", function()
		local S = newState()
		local p = block(S, "A", Vector3.new(0, 1, 0), Vector3.new(4, 2, 2))
		Gizmo.begin()
		Gizmo.dragResize(Enum.NormalId.Right, 4)
		t.near(p.Size, Vector3.new(8, 2, 2))
		local lo, hi = Arrange.boundsOf(p)
		t.near(lo.X, -2, 1e-4, "la cara izquierda no se movio")
		t.near(hi.X, 6)
		Gizmo.dragResize(Enum.NormalId.Right, -10)
		t.ok(p.Size.X >= 0.2 - 1e-3, "nunca menos de 0.2, salio " .. tostring(p.Size))
		lo = Arrange.boundsOf(p)
		t.near(lo.X, -2, 1e-4, "encogiendo tampoco se mueve la cara contraria")
		Gizmo.finish()
	end)

	t.test("tamano en una parte girada usa sus propios ejes", function()
		local S = newState()
		local p = block(S, "A", Vector3.new(0, 1, 0), Vector3.new(4, 2, 2))
		p.CFrame = CFrame.new(0, 1, 0) * CFrame.Angles(0, math.rad(90), 0)
		Gizmo.begin()
		Gizmo.dragResize(Enum.NormalId.Right, 2)
		Gizmo.finish()
		t.near(p.Size, Vector3.new(6, 2, 2))
		local lo, hi = Arrange.boundsOf(p)
		t.near(hi.Z - lo.Z, 6, 1e-3, "girada 90 grados, su X local es la Z del mundo")
	end)

	t.test("sin seleccion no empieza ningun arrastre", function()
		local S = newState()
		Gizmo.begin()
		t.no(S.gizmoDrag)
		t.no(S.holdPose)
		Gizmo.dragMove(Enum.NormalId.Right, 4)
		Gizmo.finish()
	end)
end
