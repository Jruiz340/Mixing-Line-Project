-- LobbyFauna: los animales del parque y de las zonas tematicas (cliente).
-- Aqui se mira que cada especie se arme con su detalle, que todos piensen
-- y se muevan un buen rato sin romperse ni salirse de su zona, que las
-- persecuciones pasen, que reaccionen al jugador y que los eventos puedan
-- mandar en ellos. Lo bonito se mira en Studio.

local StarterScripts = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
local LobbyFauna = require(StarterScripts:WaitForChild("LobbyFauna"))
local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))
local AnimalEvents = require(Modules:WaitForChild("AnimalEvents"))

local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end

return function(t)
	t.test("cada especie de la lista existe, tiene nombre y vive en una zona que existe", function()
		local kinds = 0
		for _, line in ipairs(LobbyFauna.POPULATION) do
			t.ok(LobbyFauna.SPECIES[line[1]], line[1])
			t.ok(line[3] == "parque" or Lobby.BIOME_BY_ID[line[3]], line[1] .. " en " .. line[3])
			if line.family then
				t.ok(LobbyFauna.SPECIES[line.family[1]], line.family[1])
			end
			if line.home then
				t.ok(Lobby.LANDMARKS[line.home], line.home)
			end
		end
		for kind in pairs(LobbyFauna.SPECIES) do
			kinds += 1
			t.ok(AnimalEvents.NAMES[kind], kind .. " tiene nombre")
		end
		t.ok(kinds >= 50, "especies: " .. kinds)
	end)

	t.test("cada animal tiene su detalle: ojos con brillo y muchas piezas", function()
		local folder = Instance.new("Folder")
		local fauna = LobbyFauna.create(folder)
		local seen = {}
		for _, a in ipairs(fauna.animals) do
			if not seen[a.kind] then
				seen[a.kind] = true
				local b = a.body
				t.ok(b.main ~= nil, a.kind .. " tiene cuerpo")
				if b.voxel then
					-- (16/11/2026) animal voxel de Grok: piezas en el modelo, con su esqueleto
					local parts = 0
					for _, d in ipairs(b.model:GetDescendants()) do
						if d:IsA("BasePart") then
							parts += 1
						end
					end
					t.ok(parts >= 6, a.kind .. " (voxel) tiene piezas: " .. parts)
					t.ok(b.model:FindFirstChild("Motor_body", true) ~= nil, a.kind .. " (voxel) tiene esqueleto")
					continue
				end
				local eyes, parts = 0, 0
				for p in pairs(b.rest) do
					parts += 1
					if b.role[p] == "eye" then
						eyes += 1
					end
				end
				t.ok(parts >= 6, a.kind .. " tiene piezas: " .. parts)
				-- (El noob es el modelo del dueño: su cara es una calcomania.)
				if not (a.def.fly or a.def.swim or a.def.snake or a.def.roll or a.def.small or a.kind == "escorpion" or a.kind == "noob") then
					t.ok(eyes >= 6, a.kind .. " con ojos de tres piezas (" .. eyes .. ")")
				end
			end
		end
	end)

	t.test("todos piensan y se mueven dos minutos sin salirse, hay persecuciones y reaccionan al jugador", function()
		local folder = Instance.new("Folder")
		local fauna = LobbyFauna.create(folder)
		t.ok(#fauna.animals >= 140, "animales: " .. #fauna.animals)
		local t0 = os.clock()
		local chased, fled = {}, false
		local eye = Lobby.polar(337.5, 380)
		local bunny
		for _, a in ipairs(fauna.animals) do
			if a.kind == "conejo" and a.biome == "parque" then
				bunny = a
			end
		end
		for k = 1, 1200 do
			-- El jugador llega corriendo junto a un conejo del parque.
			if bunny and k % 100 == 1 then
				fauna.setPlayer(bunny.pos + Vector3.new(3, 0, 0), Vector3.new(16, 0, 0), 0)
			end
			local parts, cframes = fauna.step(t0 + k * 0.1, 0.1, eye, true, k % 200 ~= 0)
			t.eq(#parts, #cframes)
			for _, a in ipairs(fauna.animals) do
				if a.hunting then
					chased[a.kind] = true
				end
			end
			if bunny and bunny.fleeing and bunny.fleeing.player then
				fled = true
			end
		end
		for _, a in ipairs(fauna.animals) do
			local r = flat(a.pos - Lobby.ORIGIN).Magnitude
			t.ok(r < Lobby.GROUND_RADIUS - 5, a.kind .. " dentro del parque (" .. math.floor(r) .. ")")
			t.ok(a.pos == a.pos, a.kind .. " sin NaN")
			if a.mode ~= "circle" and a.mode ~= "follow" and not a.def.fly and a.biome ~= "parque" then
				local b = Lobby.biomeAt(a.pos)
				t.ok(b ~= nil and b.id == a.biome, a.kind .. " en su zona (" .. tostring(a.mode) .. " " .. tostring(a.biome) .. " r=" .. math.floor(r) .. " estado=" .. tostring(a.noob and a.noob.state or (a.trabajo and a.trabajo.fase)) .. " act=" .. tostring(a.trabajo and a.trabajo.act and a.trabajo.act.id) .. " oculto=" .. tostring(a.hidden) .. ")")
			end
		end
		for _, kind in ipairs({ "zorro", "coyote", "leona", "zorroartico" }) do
			t.ok(chased[kind], kind .. " persiguio a alguien")
		end
		-- (21/11/2026, el dueño: que no se alerten ni corran de ti)
		t.ok(not fled, "el conejo ya no huye si llegas corriendo")
		t.eq(fauna.weather(), "invierno", "nieve en el invierno")
	end)

	t.test("los noobs salen de su portal y hacen cosas con los animales", function()
		local fauna = LobbyFauna.create(Instance.new("Folder"))
		-- (22/11/2026) cinco del portal y cuatro de oficio por zona
		local noobs, oficios = {}, {}
		for _, n in ipairs(fauna.byKind.noob or {}) do
			table.insert(n.mode == "oficio" and oficios or noobs, n)
		end
		t.eq(#noobs, 40, "cinco del portal por zona")
		t.eq(#oficios, 64, "ocho de oficio por zona")
		for _, n in ipairs(oficios) do
			t.ok(type(n.oficio) == "string", "cada uno con su oficio")
		end
		local t0 = os.clock()
		local seen = { out = false, task = false, ride = false, back = false }
		local outside = 0
		-- Pasos de 0.4 s (la fauna es lenta en Lune): 100 s de parque.
		-- (21/11/2026: 160 s; con los paseos más largos de los animales, a
		-- veces en 100 s ningún noob llegaba a montar: la prueba fallaba al azar)
		-- (22/11/2026: 280 s; las zonas son más largas y el portal está más lejos)
		for k = 1, 700 do
			-- (22/11/2026: con las rutas de los noobs la prueba es larga: se
			-- cede el turno de vez en cuando para que Studio no la corte)
			if k % 20 == 0 and task then
				task.wait()
			end
			fauna.step(t0 + k * 0.4, 0.4, Lobby.ORIGIN, true, true)
			for _, n in ipairs(noobs) do
				local s = n.noob
				if s then
					if not n.hidden then
						seen.out = true
						if k % 25 == 0 and Lobby.biomeAt(n.pos) == nil then
							outside += 1
						end
					end
					if s.state == "task" then
						seen.task = true
					elseif s.state == "ride" then
						seen.ride = true
					elseif s.state == "leave" then
						seen.back = true
					end
				end
			end
		end
		t.eq(outside, 0, "los noobs andan por su zona")
		t.ok(seen.out, "salen del portal")
		t.ok(seen.task, "hacen tareas con los animales")
		t.ok(seen.ride, "alguno monta")
		t.ok(seen.back, "vuelven al portal")
	end)

	t.test("los eventos mandan: la gallina persigue al que se lleva su pollito", function()
		local folder = Instance.new("Folder")
		local fauna = LobbyFauna.create(folder)
		local chick
		for _, a in ipairs(fauna.animals) do
			if a.kind == "pollito" and a.mother then
				chick = a
			end
		end
		t.ok(chick, "hay un pollito con madre")
		local hen = chick.mother
		local me = hen.pos + Vector3.new(20, 2.8, 0)
		fauna.setPlayer(me, Vector3.zero, 0)
		chick.override = { kind = "carried" }
		hen.override = { kind = "chase", speed = 15, every = 4, burst = 24, burstLen = 0.9 }
		local before = flat(hen.pos - me).Magnitude
		local t0 = os.clock()
		for k = 1, 10 do
			fauna.step(t0 + k * 0.1, 0.1, me, true)
		end
		t.ok(flat(hen.pos - me).Magnitude < before - 10, "la gallina se acerca")
		t.ok((chick.pos - (me + Vector3.new(0, 2.5, 0))).Magnitude < 0.01, "el pollito va en tu cabeza")
		-- Acariciar a un perro: te sigue.
		local dog
		for _, a in ipairs(fauna.animals) do
			if a.kind == "perro" and a.biome == "parque" then
				dog = a
			end
		end
		fauna.pet(dog)
		t.eq(dog.override and dog.override.kind, "follow", "el perro te sigue")
	end)
end
