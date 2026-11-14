--[[
	Pistas: los siete planetas y sus guardianes (14/11/2026,
	PLAN_MUNDOS_Y_GUARDIANES.md). Los guardianes son skins: salen en silueta
	gris en la tienda hasta liberarlos, y el servidor no los vende antes.
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Pistas = require(Modules:WaitForChild("Pistas"))
local Skins = require(Modules:WaitForChild("Skins"))
local Lobby = require(Modules:WaitForChild("Lobby"))

return function(t)
	t.test("las 36 skins 3D, cada una en un solo sitio", function()
		local seen = {}
		local function add(id, where)
			t.ok(seen[id] == nil, id .. " repetida (" .. where .. ")")
			seen[id] = where
			local skin = Skins.byId(id)
			t.ok(skin ~= nil and Skins.kindOf(skin) == "figure", id .. " es un personaje")
		end
		t.eq(#Pistas.LIST, 7)
		for _, p in ipairs(Pistas.LIST) do
			t.eq(#p.menores, 3, p.id .. ": tres Menores")
			add(p.mayor, p.id)
			for _, id in ipairs(p.menores) do
				add(id, p.id)
			end
		end
		for _, id in ipairs(Pistas.NUCLEO.guardians) do
			add(id, "nucleo")
		end
		for _, id in ipairs(Pistas.CAMP) do
			add(id, "campamento")
		end
		for _, f in ipairs(Skins.FIGURES) do
			t.ok(seen[f[1]] ~= nil, f[1] .. " tiene sitio")
		end
	end)

	t.test("los niveles y las zonas existen", function()
		local levels = Modules:WaitForChild("Levels")
		for _, p in ipairs(Pistas.LIST) do
			t.ok(#p.levels <= 3, p.id .. ": como mucho 3 niveles más el del Guardián")
			for _, id in ipairs(p.levels) do
				t.ok(levels:FindFirstChild(id) ~= nil, "existe el nivel " .. id)
			end
			if p.boss then
				t.ok(levels:FindFirstChild(p.boss) ~= nil, "existe el nivel " .. p.boss)
			end
			for _, z in ipairs(p.zones) do
				t.ok(Lobby.BIOME_BY_ID[z] ~= nil, "existe la zona " .. z)
			end
		end
	end)

	t.test("liberar: cada nivel libera a su Menor, el del Guardián al Mayor", function()
		t.eq(next(Pistas.freed(nil)), nil, "sin progreso, nadie")
		local freed = Pistas.freed({ PrimeraLuz = { done = true }, Persecucion = { done = false, best = 0.9 }, RutaDeAmbar = true })
		t.ok(freed.flor_cerezo, "Primera Luz libera a la Flor de Cerezo")
		t.ok(not freed.abuelo_obrero, "un nivel sin acabar no libera")
		t.ok(freed.t_rex, "Ruta de Ámbar (el Guardián) libera al T-Rex")
		t.ok(Pistas.locked("oso_polar", freed), "el Oso Polar sigue enmudecido")
		t.ok(not Pistas.locked("flor_cerezo", freed))
		t.ok(not Pistas.locked("morita", nil), "Morita no es guardiana")
		t.ok(Pistas.locked("teseracto", freed), "los del Núcleo esperan al final")
		t.ok(Pistas.lockText("flor_cerezo").how:find("nivel 1") ~= nil)
		t.eq(Pistas.lockText("morita"), nil)
	end)

	t.test("la tienda no vende un guardián enmudecido", function()
		local wallet = Skins.wallet({ notas = 100000 })
		local locked = Skins.stats({}, {})
		local after, why = Skins.buy(wallet, "flor_cerezo", locked)
		t.eq(after, nil, "enmudecida: no se vende")
		t.ok(typeof(why) == "string" and why ~= "", "dice por qué")
		local stats = Skins.stats({ PrimeraLuz = { done = true } }, {})
		t.ok(Skins.buy(wallet, "flor_cerezo", stats) ~= nil, "liberada: se vende")
		t.ok(Skins.buy(wallet, "morita", locked) ~= nil, "Morita, siempre")
		t.ok(Skins.buy(wallet, "arcoiris", locked) ~= nil or Skins.byId("arcoiris") == nil, "las líneas no cambian")
		-- lo que ya era tuyo, sigue siéndolo
		local mine = Skins.wallet({ skins = { oso_polar = true } })
		t.ok(Skins.owns(mine, Skins.byId("oso_polar"), locked, nil), "comprado antes: sigue siendo tuyo")
	end)
end
