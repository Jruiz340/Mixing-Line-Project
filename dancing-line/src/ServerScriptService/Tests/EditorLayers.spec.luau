-- Capas del editor (Editor/Layers): ocultar, aislar, bloquear. Son de la
-- sesion: no viajan a los datos.

local Editor = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts"):WaitForChild("Editor")
local Layers = require(Editor:WaitForChild("Layers"))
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
	Layers.bind(S)
	Arrange.bind(S)
	History.bind(S)
	Selection.bind(S)
	Timeline.bind(S)
	Scene.bind(S)
	Common.bind(S)
	S.reapplyLayers = Layers.apply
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

local function only(S, obj)
	S.selected = { [obj] = true }
end

local function named(S, name)
	return S.scene:FindFirstChild(name)
end

return function(t)
	t.test("ocultar: no se ve, no se toca, no se elige, y se suelta", function()
		local S = newState()
		local a = block(S, "A", 0)
		block(S, "B", 5)
		only(S, a)
		t.eq(Layers.hide(), 1)
		t.eq(a.LocalTransparencyModifier, 1)
		t.eq(a.CanQuery, false)
		t.eq(#Selection.selectedList(), 0)
		Arrange.selectAll()
		local list = Selection.selectedList()
		t.eq(#list, 1, "elegir todo se salta lo oculto")
		t.eq(list[1].Name, "B")
		t.eq(select(1, Layers.counts()), 1)
	end)

	t.test("ver todo lo devuelve", function()
		local S = newState()
		local a = block(S, "A", 0)
		only(S, a)
		Layers.hide()
		Layers.showAll()
		t.eq(a.LocalTransparencyModifier, 0)
		t.eq(a.CanQuery, true)
	end)

	t.test("aislar: todo lo demas se oculta", function()
		local S = newState()
		local a = block(S, "A", 0)
		local b = block(S, "B", 5)
		local c = block(S, "C", 9)
		only(S, a)
		t.eq(Layers.isolate(), 2)
		t.eq(a.LocalTransparencyModifier, 0)
		t.eq(b.LocalTransparencyModifier, 1)
		t.eq(c.LocalTransparencyModifier, 1)
	end)

	t.test("bloquear: se ve pero no se toca ni se elige", function()
		local S = newState()
		local a = block(S, "A", 0)
		only(S, a)
		Layers.lock()
		t.eq(a.LocalTransparencyModifier, 0)
		t.eq(a.CanQuery, false)
		t.no(Selection.pickable(a))
		Layers.unlockAll()
		t.ok(Selection.pickable(a))
		t.eq(a.CanQuery, true)
	end)

	t.test("lo oculto sigue oculto despues de deshacer (que reconstruye la pieza)", function()
		local S = newState()
		local a = block(S, "A", 0)
		only(S, a)
		History.snapshot()
		a.CFrame += Vector3.new(4, 0, 0)
		only(S, a)
		Layers.hide()
		History.undo()
		local back = named(S, "A")
		t.near(back.CFrame.Position.X, 0, 1e-4)
		t.eq(back.LocalTransparencyModifier, 1, "vuelve oculta")
		t.eq(back.CanQuery, false)
	end)

	t.test("colocar, ocultar y deshacer: lo colocado se quita igual", function()
		local S = newState()
		block(S, "A", 0)
		History.snapshot()
		local fresh = block(S, "Nuevo", 10)
		only(S, fresh)
		Layers.hide()
		History.undo()
		t.no(named(S, "Nuevo"), "el paso de colocar se cerro antes de darle id")
	end)

	t.test("las capas no viajan a los datos del nivel", function()
		local S = newState()
		local a = block(S, "A", 0)
		only(S, a)
		Layers.hide()
		local data = History.serialize()
		t.eq(#data, 1)
		t.eq(data[1].tr, 0, "la transparencia guardada es la de verdad")
	end)
end
