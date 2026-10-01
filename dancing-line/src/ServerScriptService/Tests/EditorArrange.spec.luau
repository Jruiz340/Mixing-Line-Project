-- Las herramientas de construccion del editor (Editor/Arrange): repetir,
-- alinear, repartir, reflejar, elegir y llevar a la linea.

local Editor = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts"):WaitForChild("Editor")
local Arrange = require(Editor:WaitForChild("Arrange"))
local History = require(Editor:WaitForChild("History"))
local Selection = require(Editor:WaitForChild("Selection"))
local Timeline = require(Editor:WaitForChild("Timeline"))
local Scene = require(Editor:WaitForChild("Scene"))
local Common = require(Editor:WaitForChild("Common"))
local Track = require(game:GetService("ReplicatedStorage"):WaitForChild("DancingLine"):WaitForChild("Track"))

-- Si una instancia sirve de clave de tabla (en Roblox siempre; en Lune una
-- misma instancia puede llegar como dos valores distintos).
local function stableIdentity()
	local parent, child = Instance.new("Folder"), Instance.new("Folder")
	child.Parent = parent
	return ({ [child] = true })[parent:GetChildren()[1]] == true
end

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
	return p
end

local function choose(S, list)
	S.selected = {}
	for _, obj in ipairs(list) do
		S.selected[obj] = true
	end
end

local function at(part)
	return part.CFrame.Position
end

local function count(S)
	return #S.scene:GetChildren()
end

return function(t)
	t.test("boundsOf: una parte girada 90 grados cambia de eje", function()
		local S = newState()
		local p = block(S, "A", Vector3.new(0, 1, 0), Vector3.new(10, 2, 2))
		p.CFrame = CFrame.new(0, 1, 0) * CFrame.Angles(0, math.rad(90), 0)
		local lo, hi = Arrange.boundsOf(p)
		t.near(hi.X - lo.X, 2, 1e-3)
		t.near(hi.Z - lo.Z, 10, 1e-3)
	end)

	t.test("repetir en fila: copias pegadas en +X, todo queda elegido", function()
		local S = newState()
		local a = block(S, "A", Vector3.new(0, 1, 0), Vector3.new(4, 2, 2))
		choose(S, { a })
		t.eq(Arrange.repeatRow("+x", 3, 0), 3)
		t.eq(count(S), 4)
		local xs = {}
		for _, obj in ipairs(S.scene:GetChildren()) do
			table.insert(xs, at(obj).X)
		end
		table.sort(xs)
		t.near(xs[1], 0)
		t.near(xs[2], 4)
		t.near(xs[3], 8)
		t.near(xs[4], 12)
		t.eq(#Selection.selectedList(), 4)
	end)

	t.test("repetir en fila hacia -Z con hueco", function()
		local S = newState()
		local a = block(S, "A", Vector3.new(0, 1, 0), Vector3.new(2, 2, 3))
		choose(S, { a })
		Arrange.repeatRow("-z", 2, 1)
		local zs = {}
		for _, obj in ipairs(S.scene:GetChildren()) do
			table.insert(zs, at(obj).Z)
		end
		table.sort(zs)
		t.near(zs[1], -8)
		t.near(zs[2], -4)
		t.near(zs[3], 0)
	end)

	t.test("repetir se deshace de una vez", function()
		local S = newState()
		local a = block(S, "A", Vector3.new(0, 1, 0))
		choose(S, { a })
		Arrange.repeatRow("+x", 5, 0)
		t.eq(count(S), 6)
		History.undo()
		t.eq(count(S), 1)
	end)

	t.test("repetir en rejilla 3 x 2", function()
		local S = newState()
		local a = block(S, "A", Vector3.new(0, 1, 0), Vector3.new(2, 2, 2))
		choose(S, { a })
		t.eq(Arrange.repeatGrid(3, 2, 0), 5)
		t.eq(count(S), 6)
		local lo, hi = Arrange.boundsOfAll(S.scene:GetChildren())
		t.near(hi.X - lo.X, 6)
		t.near(hi.Z - lo.Z, 4)
	end)

	t.test("alinear: min, centro y max en un eje", function()
		local S = newState()
		local a = block(S, "A", Vector3.new(0, 1, 0), Vector3.new(2, 2, 2))
		local b = block(S, "B", Vector3.new(10, 5, 3), Vector3.new(4, 2, 2))
		choose(S, { a, b })
		Arrange.align("x", "min")
		local la = Arrange.boundsOf(S.scene:FindFirstChild("A"))
		local lb = Arrange.boundsOf(S.scene:FindFirstChild("B"))
		t.near(la.X, -1)
		t.near(lb.X, -1)
		t.near(at(S.scene:FindFirstChild("B")).Y, 5, 1e-4, "los otros ejes no cambian")
		Arrange.align("y", "max")
		local _, ha = Arrange.boundsOf(S.scene:FindFirstChild("A"))
		local _, hb = Arrange.boundsOf(S.scene:FindFirstChild("B"))
		t.near(ha.Y, 6)
		t.near(hb.Y, 6)
		Arrange.align("z", "center")
		t.near(at(S.scene:FindFirstChild("A")).Z, 1.5)
		t.near(at(S.scene:FindFirstChild("B")).Z, 1.5)
	end)

	t.test("repartir: huecos iguales, los extremos quietos", function()
		local S = newState()
		local a = block(S, "A", Vector3.new(0, 1, 0), Vector3.new(2, 2, 2))
		local b = block(S, "B", Vector3.new(3, 1, 0), Vector3.new(2, 2, 2))
		local c = block(S, "C", Vector3.new(4, 1, 0), Vector3.new(4, 2, 2))
		local d = block(S, "D", Vector3.new(20, 1, 0), Vector3.new(2, 2, 2))
		choose(S, { a, b, c, d })
		t.ok(Arrange.distribute("x"))
		local function x(name) return at(S.scene:FindFirstChild(name)).X end
		t.near(x("A"), 0, 1e-4, "el primero quieto")
		t.near(x("D"), 20, 1e-4, "el ultimo quieto")
		-- Ocupan 2 + 2 + 4 + 2 = 10 de un tramo de 22: tres huecos de 4.
		t.near(x("B"), 6)
		t.near(x("C"), 13)
	end)

	t.test("reflejar en X: posiciones al otro lado y rampas mirando al reves", function()
		local S = newState()
		local a = block(S, "A", Vector3.new(0, 1, 0))
		local w = Instance.new("WedgePart")
		w.Name = "Rampa"
		w.Size = Vector3.new(2, 2, 4)
		-- La rampa sube hacia +X (girada 90 grados).
		w.CFrame = CFrame.new(10, 1, 0) * CFrame.Angles(0, math.rad(90), 0)
		w.Parent = S.scene
		choose(S, { a, w })
		local before = w.CFrame.LookVector
		Arrange.mirror("x")
		local wa = S.scene:FindFirstChild("Rampa")
		-- La caja de los dos va de x = -1 (el bloque) a 12 (la rampa girada
		-- ocupa de 8 a 12): el espejo esta en 5.5.
		t.near(at(S.scene:FindFirstChild("A")), Vector3.new(11, 1, 0))
		t.near(at(wa), Vector3.new(1, 1, 0))
		t.near(wa.CFrame.LookVector, Vector3.new(-before.X, before.Y, before.Z), 1e-4, "mira al otro lado en X")
		t.near(wa.CFrame.UpVector, Vector3.new(0, 1, 0), 1e-4, "sigue de pie")
	end)

	t.test("reflejar un Model lo refleja parte por parte", function()
		local S = newState()
		local model = Instance.new("Model")
		model.Name = "Escalera"
		for i = 0, 2 do
			local p = Instance.new("Part")
			p.Size = Vector3.new(2, 1 + i * 2, 2)
			p.CFrame = CFrame.new(i * 2, 0.5 + i, 0)
			p.Parent = model
		end
		model.Parent = S.scene
		choose(S, { model })
		Arrange.mirror("x")
		-- La parte mas alta estaba en x = 4; ahora esta en x = 0.
		local tallest
		for _, p in ipairs(model:GetChildren()) do
			if not tallest or p.Size.Y > tallest.Size.Y then
				tallest = p
			end
		end
		t.near(at(tallest).X, 0)
	end)

	t.test("reflejar dos veces vuelve a donde estaba", function()
		local cf = CFrame.new(3, 4, 5) * CFrame.Angles(0.3, 1.1, -0.4)
		local back = Arrange.mirrorCFrame(Arrange.mirrorCFrame(cf, "z", 2), "z", 2)
		t.near(back.Position, cf.Position)
		t.near(back.LookVector, cf.LookVector)
		t.near(back.UpVector, cf.UpVector)
	end)

	t.test("elegir todo e iguales", function()
		local S = newState()
		local a = block(S, "Bloque", Vector3.new(0, 1, 0))
		block(S, "Bloque", Vector3.new(5, 1, 0))
		block(S, "Pilar", Vector3.new(9, 1, 0))
		Arrange.selectAll()
		t.eq(#Selection.selectedList(), 3)
		choose(S, { a })
		Arrange.selectSimilar()
		local list = Selection.selectedList()
		t.eq(#list, 2)
		for _, obj in ipairs(list) do
			t.eq(obj.Name, "Bloque")
		end
	end)

	t.test("invertir la seleccion", function()
		local S = newState()
		local a = block(S, "A", Vector3.new(0, 1, 0))
		block(S, "B", Vector3.new(5, 1, 0))
		block(S, "C", Vector3.new(9, 1, 0))
		choose(S, { a })
		Arrange.invert()
		local list = Selection.selectedList()
		if stableIdentity() then
			t.eq(#list, 2)
			for _, obj in ipairs(list) do
				t.ok(obj.Name ~= "A")
			end
		else
			-- Fuera de Roblox solo se puede comprobar que no revienta.
			t.ok(#list >= 2)
		end
	end)

	t.test("a la linea: el centro de la seleccion va a la linea en el segundo del cursor", function()
		local S = newState()
		S.track = Track.of({ 1, 2 }, 10)
		S.time = 1.5
		local a = block(S, "A", Vector3.new(-30, 4, 7))
		choose(S, { a })
		t.ok(Arrange.toLine())
		-- En 1.5 s la linea va por (10, 0, 5).
		t.near(at(S.scene:FindFirstChild("A")), Vector3.new(10, 4, 5), 1e-4, "la altura no cambia")
	end)

	t.test("al lado de la linea: justo fuera del camino, a la derecha o a la izquierda", function()
		local S = newState()
		S.track = Track.of({ 1, 2 }, 10)
		S.time = 0.5
		local a = block(S, "A", Vector3.new(-30, 4, 7), Vector3.new(2, 2, 2))
		choose(S, { a })
		t.ok(Arrange.toLine(1, 0))
		-- En 0.5 s la linea va por (5, 0, 0) hacia +X: su derecha es +Z.
		-- Medio camino (3) + media pieza (1) = 4.
		t.near(at(S.scene:FindFirstChild("A")), Vector3.new(5, 4, 4))
		Arrange.toLine(-1, 1)
		t.near(at(S.scene:FindFirstChild("A")), Vector3.new(5, 4, -5), 1e-4, "a la izquierda y con un stud de hueco")
	end)

	t.test("vestir la ruta: copias a lo largo del camino sin pisarlo", function()
		local S = newState()
		-- Un tramo de 40 studs en +X, otro de 40 en +Z y la cola.
		S.track = Track.of({ 4, 8 }, 10)
		local a = block(S, "Farol", Vector3.new(0, 3, 0), Vector3.new(2, 6, 2))
		choose(S, { a })
		local n = Arrange.dressRoute(10, 0, 0)
		t.ok(n > 8, "deberian ser varias, salieron " .. n)
		local World = require(game:GetService("ReplicatedStorage"):WaitForChild("DancingLine"):WaitForChild("World"))
		local route = table.clone(S.track.corners)
		route[3] = S.track.corners[2] + Vector3.new(20, 0, 0)
		for _, obj in ipairs(S.scene:GetChildren()) do
			if obj ~= a and obj.Name == "Farol" then
				local p = at(obj)
				t.ok(World.distanceToRoute(route, p.X, p.Z) >= 3 + 1 - 0.01, "una copia pisa el camino en " .. tostring(p))
				t.near(p.Y, 3, 1e-4, "a la altura de la plantilla")
			end
		end
		History.undo()
		t.eq(count(S), 1, "se deshace de una vez")
	end)

	t.test("vestir la ruta: un solo lado y solo un tramo de tiempo", function()
		local S = newState()
		S.track = Track.of({ 4, 8 }, 10)
		local a = block(S, "Farol", Vector3.new(0, 3, 0), Vector3.new(2, 6, 2))
		choose(S, { a })
		local n = Arrange.dressRoute(10, 1, 0, 0, 3)
		-- De 0 a 3 s cada 1 s: 4 puntos, todos en el primer tramo (+X), a la derecha (+Z).
		t.eq(n, 4)
		for _, obj in ipairs(S.scene:GetChildren()) do
			if obj ~= a then
				t.near(at(obj).Z, 4, 1e-4)
			end
		end
	end)

	t.test("sin seleccion no hace nada (ni deja un paso de historial)", function()
		local S = newState()
		block(S, "A", Vector3.new(0, 1, 0))
		t.eq(Arrange.repeatRow("+x", 3, 0), 0)
		t.no(Arrange.align("x", "min"))
		t.no(Arrange.mirror("x"))
		t.no(Arrange.toLine())
		History.undo()
		t.eq(count(S), 1)
	end)
end
