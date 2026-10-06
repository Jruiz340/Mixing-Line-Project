-- LobbyFauna: los animales de las zonas tematicas (cliente). Aqui se mira
-- que cada especie se arme, que todos piensen y se muevan un buen rato sin
-- romperse ni salirse de su zona, y que las persecuciones pasen. Lo bonito
-- se mira en Studio.

local StarterScripts = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
local LobbyFauna = require(StarterScripts:WaitForChild("LobbyFauna"))
local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))

return function(t)
	t.test("cada especie de la lista existe y vive en una zona que existe", function()
		local kinds = 0
		for _, line in ipairs(LobbyFauna.POPULATION) do
			t.ok(LobbyFauna.SPECIES[line[1]], line[1])
			t.ok(Lobby.BIOME_BY_ID[line[3]], line[1] .. " en " .. line[3])
			if line.family then
				t.ok(LobbyFauna.SPECIES[line.family[1]], line.family[1])
			end
			if line.home then
				t.ok(Lobby.LANDMARKS[line.home], line.home)
			end
		end
		for _ in pairs(LobbyFauna.SPECIES) do
			kinds += 1
		end
		t.ok(kinds >= 45, "especies: " .. kinds)
	end)

	t.test("todos piensan y se mueven dos minutos sin salirse del parque, y hay persecuciones", function()
		local folder = Instance.new("Folder")
		local fauna = LobbyFauna.create(folder)
		t.ok(#fauna.animals >= 120, "animales: " .. #fauna.animals)
		-- (Con el mismo reloj que usan al nacer: os.clock.)
		local t0 = os.clock()
		local chased = {}
		local eye = Lobby.polar(337.5, 380)
		for k = 1, 1200 do
			-- (Pensar sin colocar las piezas, salvo de vez en cuando: en
			-- Lune colocar es lento.)
			local parts, cframes = fauna.step(t0 + k * 0.1, 0.1, eye, true, k % 200 ~= 0)
			t.eq(#parts, #cframes)
			for _, a in ipairs(fauna.animals) do
				if a.hunting then
					chased[a.kind] = true
				end
			end
		end
		for _, a in ipairs(fauna.animals) do
			local r = ((a.pos - Lobby.ORIGIN) * Vector3.new(1, 0, 1)).Magnitude
			t.ok(r < Lobby.GROUND_RADIUS - 5, a.kind .. " dentro del parque (" .. math.floor(r) .. ")")
			t.ok(a.pos == a.pos, a.kind .. " sin NaN")
			if a.mode ~= "circle" and a.mode ~= "follow" and not a.def.fly then
				local b = Lobby.biomeAt(a.pos)
				t.ok(b ~= nil and b.id == a.biome, a.kind .. " en su zona")
			end
		end
		for _, kind in ipairs({ "zorro", "coyote", "leona", "zorroartico" }) do
			t.ok(chased[kind], kind .. " persiguio a alguien")
		end
		t.eq(fauna.weather(), "invierno", "nieve en el invierno")
	end)
end
