-- El catalogo del editor (Editor/Catalog): que cada pieza con constructor
-- se arme de verdad y no traiga sorpresas al nivel.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Config = require(Modules:WaitForChild("Config"))
local Editor = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts"):WaitForChild("Editor")
local Catalog = require(Editor:WaitForChild("Catalog"))

return function(t)
	local theme = Config.themes[Config.defaultTheme] or select(2, next(Config.themes))

	--[[
		Todas las piezas que se arman con codigo: que construyan algo, que
		esten ancladas y que no tengan colision (en este juego nada choca de
		verdad: el juez va por datos, ver World).
	]]
	t.test("cada pieza con constructor se arma, anclada y sin colisión", function()
		local hechas = 0
		for _, category in ipairs(Catalog.CATEGORIES) do
			for _, item in ipairs(category.items) do
				if item.build then
					local model = Instance.new("Model")
					item.build(model, Vector3.new(0, 0, 0), Random.new(7), theme)
					local parts = 0
					for _, d in ipairs(model:GetDescendants()) do
						if d:IsA("BasePart") then
							parts += 1
							t.ok(d.Anchored, item.id .. ": anclada")
							t.ok(not d.CanCollide, item.id .. ": sin colisión")
						end
					end
					t.ok(parts > 0, item.id .. ": construye algo")
					hechas += 1
				end
			end
		end
		t.ok(hechas > 10, "hay piezas con constructor en el catálogo")
	end)

	--[[
		EL FINAL DEL NIVEL. El tunel tiene que traer su propio suelo: si no,
		en mapa libre (donde el camino no regala terreno) la linea se caeria
		justo al entrar, que es el peor sitio donde puede pasar.
	]]
	t.test("túnel final: trae suelo propio y mide lo que dice el catálogo", function()
		local item = Catalog.findItem("finalTunnel")
		t.ok(item, "la pieza está en el catálogo")
		local model = Instance.new("Model")
		item.build(model, Vector3.new(0, 0, 0), Random.new(3), theme)
		local suelos, ancho = 0, 0
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") and d:GetAttribute("Floor") == true then
				suelos += 1
				ancho = d.Size.Z
			end
		end
		t.eq(suelos, 1, "un suelo, y uno solo")
		t.ok(ancho > Config.pathWidth, "el suelo del túnel es más ancho que el camino")
	end)

	t.test("boca de montaña: el hueco deja pasar el camino", function()
		local item = Catalog.findItem("mountainMouth")
		t.ok(item, "la pieza está en el catálogo")
		local model = Instance.new("Model")
		item.build(model, Vector3.new(0, 0, 0), Random.new(11), theme)
		-- Nada de la pared puede quedar delante del camino a la altura por
		-- la que pasa la linea: el hueco es el hueco.
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				local p = d.CFrame.Position
				local tapaElPaso = math.abs(p.Z) < Config.pathWidth / 2
					and (p.Y - d.Size.Y / 2) < 10
				t.ok(not tapaElPaso, "ninguna pieza tapa la entrada")
			end
		end
	end)
end
