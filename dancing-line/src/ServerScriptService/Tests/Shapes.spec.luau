-- Las formas del arte de los niveles (Shapes, 05/11/2026): las usan el kit de
-- niveles y el editor (categoría "Valle"), así que tienen que salir bien en
-- los dos: piezas válidas, apoyadas en el suelo y siempre iguales con la
-- misma semilla.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Shapes = require(Modules:WaitForChild("Shapes"))
local Editor = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts"):WaitForChild("Editor")
local Catalog = require(Editor:WaitForChild("Catalog"))

local function seeded(seed)
	local s = seed
	return function()
		s = (s * 1103515245 + 12345) % 2147483648
		return s / 2147483648
	end
end

local SHAPES = { Block = true, Wedge = true, CornerWedge = true, Cylinder = true, Ball = true }

return function(t)
	t.test("Shapes: cada pieza es válida (forma, tamaño, color) y nada queda bajo el suelo", function()
		local all = {}
		for _, category in ipairs(Shapes.EDITOR_CATEGORIES) do
			for _, item in ipairs(category.items) do
				table.insert(all, item)
			end
		end
		t.ok(#all >= 17, "valle y dunas")
		for _, item in ipairs(all) do
			local parts = item.shape(seeded(7))
			t.ok(#parts > 0, item.id .. " tiene piezas")
			for _, q in ipairs(parts) do
				t.ok(SHAPES[q.shape or "Block"] ~= nil, item.id .. ": forma " .. tostring(q.shape))
				t.ok(typeof(q.p) == "Vector3" and typeof(q.s) == "Vector3", item.id .. ": posición y tamaño")
				t.ok(q.s.X > 0 and q.s.Y > 0 and q.s.Z > 0, item.id .. ": tamaño positivo")
				t.ok(typeof(q.c) == "table" and #q.c == 3, item.id .. ": color")
				-- las que no giran en X/Z: su base no baja del suelo (0)
				local r = q.r or { 0, 0, 0 }
				if (r[1] or 0) == 0 and (r[3] or 0) == 0 then
					t.ok(q.p.Y - q.s.Y / 2 >= -0.05, item.id .. ": " .. tostring(q.n) .. " no se hunde")
				end
			end
		end
	end)

	t.test("Shapes: una pirámide son cuatro cuñas de esquina que juntan la punta en el centro", function()
		local parts = Shapes.pyramid("P", Vector3.zero, 8, 6, { 1, 2, 3 }, 0)
		t.eq(#parts, 4)
		for _, q in ipairs(parts) do
			t.eq(q.shape, "CornerWedge")
			t.near(q.s.X, 4)
			t.near(q.s.Y, 6)
			-- cada cuarto, a un cuarto del ancho del centro
			t.near(math.abs(q.p.X), 2, 1e-3)
			t.near(math.abs(q.p.Z), 2, 1e-3)
		end
	end)

	t.test("Shapes: con la misma semilla sale lo mismo", function()
		local a = Shapes.conePine(18, nil, seeded(3))
		local b = Shapes.conePine(18, nil, seeded(3))
		t.eq(#a, #b)
		for i = 1, #a do
			t.near(a[i].p.X, b[i].p.X)
			t.near(a[i].s.Y, b[i].s.Y)
		end
	end)

	t.test("Shapes: el editor tiene la categoría Valle antes de Marcadores", function()
		local valle, keys = nil, nil
		for i, category in ipairs(Catalog.CATEGORIES) do
			if category.id == "valle" then
				valle = i
			elseif category.id == "keys" then
				keys = i
			end
		end
		t.ok(valle ~= nil, "hay categoría Valle")
		t.ok(keys == nil or valle < keys, "va antes de Marcadores")
		local cat = Catalog.CATEGORIES[valle]
		t.ok(#cat.items >= #Shapes.EDITOR_ITEMS + 2, "con las formas, la meseta y el fondo")
		local dunas = Catalog.CATEGORIES[valle + 1]
		t.eq(dunas and dunas.id, "dunas")
		for _, item in ipairs(dunas.items) do
			local model = Instance.new("Model")
			item.build(model, Vector3.zero, Random.new(2), {})
			t.ok(#model:GetChildren() > 0, item.id .. " se arma")
		end
		-- y "Nieve" detrás (el tercer nivel), con su luz de Neon
		local nieve = Catalog.CATEGORIES[valle + 2]
		t.eq(nieve and nieve.id, "nieve")
		local neon = 0
		for _, item in ipairs(nieve.items) do
			local model = Instance.new("Model")
			item.build(model, Vector3.zero, Random.new(3), {})
			t.ok(#model:GetChildren() > 0, item.id .. " se arma")
			for _, d in ipairs(model:GetChildren()) do
				if d:IsA("BasePart") and d.Material == Enum.Material.Neon then
					neon += 1
				end
			end
		end
		t.ok(neon >= 2, "la ventana de la cabaña y el farol, de Neon")
		-- y cada item se arma en piezas de verdad
		for _, item in ipairs(cat.items) do
			local model = Instance.new("Model")
			item.build(model, Vector3.zero, Random.new(1), {})
			local n = 0
			for _, d in ipairs(model:GetDescendants()) do
				if d:IsA("BasePart") then
					n += 1
				end
			end
			t.ok(n > 0, item.id .. " se arma")
		end
	end)
end
