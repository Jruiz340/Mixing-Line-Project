-- Las 36 skins 3D (ReplicatedStorage.DancingLine.LineSkins, 03/11/2026):
-- que todas se arman, corren, giran, caen, mueren y reviven sin errores.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local LineSkins = require(Modules:WaitForChild("LineSkins"))

return function(t)
	t.test("skins 3D: 36 en el catalogo, con nombre, tema y rareza", function()
		local list = LineSkins.list()
		t.eq(#list, 36)
		for _, entry in ipairs(list) do
			t.ok(typeof(entry.id) == "string" and #entry.name > 0 and #entry.theme > 0, entry.id)
			t.ok(entry.rarity == "Rara" or entry.rarity == "Épica" or entry.rarity == "Legendaria", entry.id .. " " .. tostring(entry.rarity))
		end
	end)

	t.test("skins 3D: la tienda (Skins.FIGURES) coincide con el paquete", function()
		local Skins = require(Modules:WaitForChild("Skins"))
		local byId = {}
		for _, entry in ipairs(LineSkins.list()) do
			byId[entry.id] = entry
		end
		t.eq(#Skins.FIGURES, 36)
		for _, f in ipairs(Skins.FIGURES) do
			local entry = byId[f[1]]
			t.ok(entry ~= nil, "existe " .. f[1])
			if entry then
				t.eq(f[2], entry.name, f[1] .. " nombre")
				t.eq(f[3], entry.theme, f[1] .. " tema")
				t.eq(f[4], entry.rarity, f[1] .. " rareza")
			end
			local skin = Skins.byId(f[1])
			t.ok(skin and Skins.kindOf(skin) == "figure" and skin.price and skin.price > 0, f[1] .. " se vende")
		end
		local w = Skins.wallet({ figure = "morita", skins = { morita = true } })
		t.eq(w.figure, "morita", "la cartera guarda el personaje")
		t.eq(Skins.wallet({ figure = "oro" }).figure, "sinfigura", "un diseño que no es personaje no vale")
	end)

	t.test("skins 3D: girar no hace animación (solo correr, caer, impulso)", function()
		local folder = Instance.new("Folder")
		local skin = LineSkins.create("dragon_bebe", { parent = folder, scale = 1 })
		local cf = CFrame.new(0, 1, 0)
		for k = 1, 12 do
			local dir = k % 2 == 0 and Vector3.new(1, 0, 0) or Vector3.new(0, 0, -1)
			cf = CFrame.lookAt(cf.Position + dir * 0.4, cf.Position + dir * 1.4)
			skin:update(1 / 30, cf, { direction = dir })
		end
		skin:notifyTurn(1)
		t.eq(skin.state.turn, 0, "sin reacción de giro")
		t.ok(skin.state.turns >= 10, "los giros se cuentan igual")
		skin:destroy()
		folder:Destroy()
	end)

	t.test("skins 3D: cada una corre, gira, cae, muere y revive", function()
		for _, entry in ipairs(LineSkins.list()) do
			local folder = Instance.new("Folder")
			local ok, err = pcall(function()
				local skin = LineSkins.create(entry.id, { parent = folder, scale = 1.4 })
				local cf = CFrame.new(0, 1, 0)
				for k = 1, 20 do
					local dir = k < 10 and Vector3.new(0, 0, -1) or Vector3.new(1, 0, 0)
					cf = CFrame.lookAt(cf.Position + dir * 0.4, cf.Position + dir * 1.4)
					skin:update(1 / 30, cf, { direction = dir, airborne = k > 15 })
				end
				skin:die()
				skin:update(1 / 30, cf)
				skin:revive()
				skin:update(1 / 30, cf, { speed = 0 })
				skin:destroy()
			end)
			t.ok(ok, entry.id .. ": " .. tostring(err))
			folder:Destroy()
		end
	end)
end
