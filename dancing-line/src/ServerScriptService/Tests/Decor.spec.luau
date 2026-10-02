--[[
	Decor: la biblioteca de diseños 3D (106, en 11 categorías). La escribió
	otra sesión sin Studio, así que esto comprueba lo que se puede
	comprobar sin mirar: que cada diseño se construye, que es solo
	decorado (nada que choque) y que con la misma semilla sale igual.
]]

local Decor = require(game:GetService("ReplicatedStorage"):WaitForChild("DancingLine"):WaitForChild("Decor"))

return function(t)
	t.test("cada diseño se construye y es solo decorado", function()
		local ids = Decor.list()
		t.ok(#ids > 50, "la biblioteca trae los diseños")
		for _, id in ipairs(ids) do
			for seed = 1, 3 do
				local m = Instance.new("Model")
				local n = Decor.build(id, m, CFrame.new(), { seed = seed })
				t.ok(n and n > 0, id .. " no construyó nada")
				for _, p in ipairs(m:GetChildren()) do
					if p:IsA("BasePart") then
						t.ok(p.Anchored, id .. ": sin anclar")
						t.no(p.CanCollide, id .. ": choca, y es decorado")
					end
				end
			end
		end
	end)

	t.test("misma semilla, mismo diseño", function()
		local a, b = Instance.new("Model"), Instance.new("Model")
		Decor.build("roble", a, CFrame.new(), { seed = 5 })
		Decor.build("roble", b, CFrame.new(), { seed = 5 })
		t.eq(#a:GetChildren(), #b:GetChildren())
	end)

	t.test("detail 1 cuesta menos que detail 3", function()
		local poco, mucho = Instance.new("Model"), Instance.new("Model")
		Decor.build("pino", poco, CFrame.new(), { seed = 2, detail = 1 })
		Decor.build("pino", mucho, CFrame.new(), { seed = 2, detail = 3 })
		t.ok(#poco:GetChildren() <= #mucho:GetChildren(), "para el fondo, menos partes")
	end)

	t.test("el catálogo del editor puede usarlos tal cual", function()
		-- El editor llama build(model, at, rng, theme), como Scenery.tree.
		local total = 0
		for _, category in ipairs(Decor.CATEGORIES) do
			for _, item in ipairs(category.items) do
				total += 1
				t.ok(typeof(item.build) == "function", item.id .. ": sin build")
				t.ok(typeof(item.size) == "Vector3", item.id .. ": sin tamaño")
				t.ok(typeof(item.label) == "string", item.id .. ": sin nombre")
			end
		end
		t.ok(total > 50, "hay diseños en las categorías")
	end)
end
