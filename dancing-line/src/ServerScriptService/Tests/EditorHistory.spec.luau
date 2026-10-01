-- El historial del editor (Editor/History): deshacer y rehacer por pasos.
-- Corre sin interfaz: un estado S minimo con un escenario de partes.

local Editor = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts"):WaitForChild("Editor")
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
		data = { meta = { bpm = 120 }, turns = { 1, 2 }, objects = {} },
	}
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

local function named(S, name)
	return S.scene:FindFirstChild(name)
end

local function x(part)
	return part.CFrame.Position.X
end

return function(t)
	t.test("mover y deshacer / rehacer", function()
		local S = newState()
		local a = block(S, "A", 0)
		S.selected = { [a] = true }
		History.snapshot()
		a.CFrame += Vector3.new(5, 0, 0)
		History.undo()
		t.eq(#S.scene:GetChildren(), 1)
		t.near(x(named(S, "A")), 0, 1e-3, "deshacer vuelve a 0")
		History.redo()
		t.eq(#S.scene:GetChildren(), 1)
		t.near(x(named(S, "A")), 5, 1e-3, "rehacer vuelve a 5")
	end)

	t.test("lo creado se deshace sin decirlo (no tiene id al cerrar el paso)", function()
		local S = newState()
		block(S, "A", 0)
		History.snapshot()
		block(S, "Nuevo", 10)
		History.undo()
		t.no(named(S, "Nuevo"), "deshacer quita lo creado")
		t.ok(named(S, "A"), "lo demas sigue")
		History.redo()
		t.ok(named(S, "Nuevo"), "rehacer lo vuelve a poner")
		t.near(x(named(S, "Nuevo")), 10, 1e-3)
	end)

	t.test("borrar y deshacer devuelve el objeto con sus atributos", function()
		local S = newState()
		local a = block(S, "A", 3)
		a:SetAttribute("Solid", true)
		a:SetAttribute("Anim", "rise")
		History.snapshot({ a })
		a:Destroy()
		t.eq(#S.scene:GetChildren(), 0)
		History.undo()
		local back = named(S, "A")
		t.ok(back)
		t.eq(back:GetAttribute("Solid"), true)
		t.eq(back:GetAttribute("Anim"), "rise")
		t.near(x(back), 3, 1e-3)
		-- Con == y no S.selected[back]: en Lune una misma instancia puede
		-- llegar como dos valores distintos (en Roblox no).
		local chosen = false
		for obj in pairs(S.selected) do
			chosen = chosen or obj == back
		end
		t.ok(chosen, "lo devuelto queda elegido")
	end)

	t.test("lo que no cambio no se reconstruye (sigue siendo la misma instancia)", function()
		local S = newState()
		local a = block(S, "A", 0)
		local c = block(S, "C", 20)
		S.selected = { [a] = true, [c] = true }
		History.snapshot()
		a.CFrame += Vector3.new(1, 0, 0)
		History.undo()
		t.ok(named(S, "C") == c, "C no se toco")
		t.ok(named(S, "A") ~= a, "A se reconstruyo")
	end)

	t.test("un paso sin cambios no se guarda", function()
		local S = newState()
		local a = block(S, "A", 0)
		S.selected = { [a] = true }
		History.snapshot()
		a.CFrame += Vector3.new(5, 0, 0)
		History.snapshot()
		-- (nada)
		History.undo()
		t.near(x(named(S, "A")), 0, 1e-3, "deshace el movimiento, no el paso vacio")
		t.eq(#S.undo, 0)
	end)

	t.test("una accion nueva borra lo que se podia rehacer", function()
		local S = newState()
		local a = block(S, "A", 0)
		S.selected = { [a] = true }
		History.snapshot()
		a.CFrame += Vector3.new(5, 0, 0)
		History.undo()
		t.eq(#S.redo, 1)
		local again = named(S, "A")
		S.selected = { [again] = true }
		History.snapshot()
		again.CFrame += Vector3.new(0, 0, 3)
		t.eq(#S.redo, 0)
	end)

	t.test("varios pasos seguidos se deshacen en orden", function()
		local S = newState()
		local a = block(S, "A", 0)
		for _ = 1, 3 do
			local live = named(S, "A")
			S.selected = { [live] = true }
			History.snapshot()
			live.CFrame += Vector3.new(1, 0, 0)
		end
		t.near(x(named(S, "A")), 3, 1e-3)
		History.undo()
		t.near(x(named(S, "A")), 2, 1e-3)
		History.undo()
		t.near(x(named(S, "A")), 1, 1e-3)
		History.redo()
		t.near(x(named(S, "A")), 2, 1e-3)
		t.ok(a ~= nil)
	end)

	t.test("tope de pasos", function()
		local S = newState()
		block(S, "A", 0)
		for i = 1, History.MAX_STEPS + 5 do
			local live = named(S, "A")
			S.selected = { [live] = true }
			History.snapshot()
			live.CFrame = CFrame.new(i, 1, 0)
		end
		History.snapshot()
		t.eq(#S.undo, History.MAX_STEPS)
	end)

	t.test("el id del historial no viaja a los datos del nivel", function()
		local S = newState()
		local a = block(S, "A", 0)
		S.selected = { [a] = true }
		History.snapshot()
		t.ok(a:GetAttribute(History.ID) ~= nil, "el objeto tiene id")
		local data = History.serialize()
		t.eq(#data, 1)
		t.no(data[1].a and data[1].a[History.ID], "EditorId no esta en los atributos guardados")
	end)

	t.test("un clon con el mismo id cuenta como objeto nuevo", function()
		local S = newState()
		local a = block(S, "A", 0)
		S.selected = { [a] = true }
		History.snapshot()
		local copy = a:Clone()
		copy.Name = "Copia"
		copy.Parent = S.scene
		History.undo()
		t.no(named(S, "Copia"), "deshacer quita el clon")
		t.ok(named(S, "A"), "y deja el original")
	end)
end
