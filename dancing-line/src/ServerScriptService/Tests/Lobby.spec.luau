-- Lobby: el parque se arma entero, con sus salas, calles, jardines y
-- disparadores, y nada queda fuera de su sitio.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))
local BoardGames = require(Modules:WaitForChild("BoardGames"))

local function cell(p)
	return (p.X - Lobby.ORIGIN.X) / Lobby.U + 20, (p.Z - Lobby.ORIGIN.Z) / Lobby.U + 20
end

local function overSomething(p)
	local gx, gy = cell(p)
	for _, room in ipairs(Lobby.ROOMS) do
		local r = room.rect
		if gx >= r[1] and gx <= r[3] and gy >= r[2] and gy <= r[4] then
			return room.id
		end
	end
	return nil
end

-- Si un punto de la rejilla se puede pisar: una sala, una calle, un
-- jardin o el sendero que lleva a el.
local function walkable(gx, gy)
	for _, room in ipairs(Lobby.ROOMS) do
		local r = room.rect
		if gx >= r[1] and gx <= r[3] and gy >= r[2] and gy <= r[4] then
			return true
		end
	end
	for _, w in ipairs(Lobby.WALKS) do
		if gx >= w[1] - 0.3 and gx <= w[3] + 0.3 and gy >= w[2] - 0.3 and gy <= w[4] + 0.3 then
			return true
		end
	end
	-- El caminito de la puerta de los amigos (del sendero a la roca).
	do
		local d = Lobby.DOOR
		local a, b = Vector2.new(d.path[1], d.path[2]), Vector2.new(d.front[1], d.front[2])
		local p = Vector2.new(gx, gy)
		local ab = b - a
		local t = math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1)
		if (p - (a + ab * t)).Magnitude < 0.5 then
			return true
		end
	end
	-- (12/11/2026) el sendero del Escenario, que rodea la cabaña de los donadores
	local sp = Lobby.STAGE_PATH or {}
	for i = 1, #sp - 1 do
		local a, b = Vector2.new(sp[i][1], sp[i][2]), Vector2.new(sp[i + 1][1], sp[i + 1][2])
		local p = Vector2.new(gx, gy)
		local ab = b - a
		local t = math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1)
		if (p - (a + ab * t)).Magnitude < 0.6 then
			return true
		end
	end
	for _, g in ipairs(Lobby.GARDENS) do
		local a, b = Vector2.new(g.from[1], g.from[2]), Vector2.new(g.at[1], g.at[2])
		local p = Vector2.new(gx, gy)
		if (p - b).Magnitude < 6 then
			return true
		end
		local ab = b - a
		local t = math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1)
		if (p - (a + ab * t)).Magnitude < 0.5 then
			return true
		end
	end
	return false
end

return function(t)
	local holder = Instance.new("Folder")
	local model = Lobby.build(holder)

	t.test("build: plaza, cinco salas, cuatro jardines y el tablero de records", function()
		t.ok(model:FindFirstChild("Plaza"))
		local rooms = 0
		for _, child in ipairs(model:GetChildren()) do
			if child.Name:sub(1, 5) == "Room_" then
				rooms += 1
			end
		end
		t.eq(rooms, #Lobby.ROOMS - 1)
		t.ok(model:FindFirstChild("RecordsBoard"), "el tablero central es hijo directo (lo busca el cliente)")
		for _, g in ipairs(Lobby.GARDENS) do
			t.ok(model:FindFirstChild("Garden_" .. g.id), g.id)
		end
		t.ok(model:FindFirstChild("PondCenter", true), "el lago dice donde nadan los patos")
		local door = model:FindFirstChild("FriendDoor", true)
		t.ok(door and door:FindFirstChild("Hinge") and door:FindFirstChild("Door"), "la puerta de los amigos, con su bisagra")
		local _, gy = cell(Lobby.doorway())
		t.ok(gy < 15, "la puerta no cae dentro del templo de la fama")
	end)

	t.test("ya no hay salas de mundo ni letreros de madera", function()
		for _, world in ipairs(Lobby.WORLDS) do
			t.no(model:FindFirstChild("Room_" .. world.id), world.id)
		end
		t.no(model:FindFirstChild("SignBoard", true))
		t.no(model:FindFirstChild("SignPost", true))
	end)

	t.test("cada edificio lleva su letrero grabado", function()
		for _, name in ipairs({ "ShopHeader", "StageHeader", "DailyHeader", "CabinHeader", "Frieze", "TutorialHeader" }) do
			local part = model:FindFirstChild(name, true)
			t.ok(part and part:FindFirstChildOfClass("SurfaceGui"), name)
		end
	end)

	t.test("las salas no se pisan entre si", function()
		for i, a in ipairs(Lobby.ROOMS) do
			for j, b in ipairs(Lobby.ROOMS) do
				if i < j then
					local ra, rb = a.rect, b.rect
					local apart = ra[3] <= rb[1] or rb[3] <= ra[1] or ra[4] <= rb[2] or rb[4] <= ra[2]
					t.ok(apart, a.id .. " / " .. b.id)
				end
			end
		end
	end)

	-- Los minijuegos tienen sus disparadores fuera de las salas, en su sitio.
	local GAME_TRIGGERS = {
		parkour = true, parkourStart = true, parkourDown = true, fish = true, parkourPuesto = true,
		portal = true,
	}

	t.test("disparadores: el tutorial y uno por sala que hace algo", function()
		local list = Lobby.triggers(model)
		local kinds = {}
		for _, trig in ipairs(list) do
			kinds[trig.kind] = (kinds[trig.kind] or 0) + 1
			if GAME_TRIGGERS[trig.kind] then
				continue
			end
			-- (29/11/2026) los de la Caverna (Taller, Escenario...): su sala
			-- está abajo, no en la rejilla de arriba
			if trig.center.Y < -40 then
				continue
			end
			t.ok(overSomething(trig.center), "disparador sobre una sala: " .. trig.id)
			if trig.kind == "level" then
				t.ok(trig.levelId and trig.world, "el circulo sabe su nivel y su mundo")
			end
		end
		t.eq(kinds.level or 0, 1, "el circulo del primer nivel")
		for _, kind in ipairs({ "shop", "music", "daily", "community", "chest" }) do
			t.eq(kinds[kind], 1, kind)
		end
	end)

	t.test("se aparece sobre la plaza (venga de donde venga)", function()
		t.eq(overSomething(Lobby.spawnFrame(nil).Position), "plaza")
		for _, world in ipairs(Lobby.WORLDS) do
			t.eq(overSomething(Lobby.spawnFrame(world.id).Position), "plaza")
		end
	end)

	t.test("la linea viva cierra la vuelta sobre la plaza", function()
		local path = Lobby.livePath()
		t.ok(#path > 10)
		t.near((path[1] - path[#path]).Magnitude, 0)
		for _, p in ipairs(path) do
			t.eq(overSomething(p), "plaza")
		end
	end)

	t.test("la tienda: casita con mostrador, sitio del tendero mirando a la plaza", function()
		local room = model:FindFirstChild("Room_tienda")
		t.ok(room and room:FindFirstChild("ShopCounter"), "el mostrador")
		t.ok(room:FindFirstChild("ShopHeader"), "el letrero TIENDA")
		local keeper = room:FindFirstChild("ShopKeeperSpot")
		t.ok(keeper, "el sitio del tendero")
		local center, toward = Lobby.roomFrame(Lobby.room("tienda"))
		t.ok(keeper.CFrame.LookVector:Dot(toward) > 0.99, "mira a la plaza")
		local spot = room:FindFirstChild("ShopSpot")
		t.ok(spot and spot:GetAttribute("Trigger") == "shop", "acercarse abre la tienda")
		t.ok((spot.CFrame.Position - center):Dot(toward) > (keeper.CFrame.Position - center):Dot(toward), "el sitio de abrir esta delante del mostrador")
	end)

	t.test("la tienda nueva: destacado, ocho vitrinas y la pasarela de lineas", function()
		local room = model:FindFirstChild("Room_tienda")
		local center, toward = Lobby.roomFrame(Lobby.room("tienda"))
		local featured = room:FindFirstChild("ShopFeatured")
		t.ok(featured, "la plataforma del destacado")
		t.ok(featured.CFrame.LookVector:Dot(toward) > 0.99, "el destacado mira a la plaza")
		for i = 1, #Lobby.SHOP_CASES do
			local case = room:FindFirstChild("ShopCase_" .. i)
			t.ok(case, "vitrina " .. i)
			if case then
				local toCenter = Vector3.new(center.X - case.CFrame.Position.X, 0, center.Z - case.CFrame.Position.Z)
				t.ok(case.CFrame.LookVector:Dot(toCenter.Unit) > 0.5, "la vitrina " .. i .. " mira hacia dentro")
			end
		end
		for i = 1, #Lobby.SHOP_RUNWAY do
			t.ok(room:FindFirstChild("ShopRunway_" .. i), "punto " .. i .. " de la pasarela")
		end
		t.ok(room:FindFirstChild("ShopRunwaySign"), "el cartel de la pasarela")
		-- Lo de las vitrinas: 8 distintos, Morita y la Pareja siempre, sin el destacado.
		local Skins = require(game:GetService("ReplicatedStorage").DancingLine.Skins)
		for day = 100, 110 do
			local list = Skins.showcaseFigures(day)
			t.eq(#list, 8, "ocho vitrinas")
			local seen = {}
			for _, s in ipairs(list) do
				t.ok(not seen[s.id], "sin repetir")
				seen[s.id] = true
			end
			t.ok(seen.morita and seen.pareja_gala, "Morita y la Pareja siempre")
			t.ok(not seen[Skins.featuredFigure(day).id], "el destacado va en el centro, no en una vitrina")
		end
	end)

	t.test("el templo de la fama: tres podios, y el tablero mira a la plaza", function()
		local room = model:FindFirstChild("Room_fama")
		for i = 1, 3 do
			t.ok(room:FindFirstChild("Podium" .. i, true), "podio " .. i)
		end
		local _, toward = Lobby.roomFrame(Lobby.room("fama"))
		t.ok(model.RecordsBoard.CFrame.LookVector:Dot(toward) > 0.99)
	end)

	--[[
		LOS NPC: andan de punto en punto del grafo. Cada punto se tiene que
		poder pisar, todo tiene que estar conectado, y un tramo que cruza la
		linea de los setos de la plaza tiene que pasar por un hueco.
	]]
	t.test("el grafo de paseo: todo se pisa y todo esta unido", function()
		local graph = Lobby.WALKERS
		local adj = {}
		for name, node in pairs(graph.nodes) do
			t.ok(walkable(node[1], node[2]), "se pisa: " .. name)
			adj[name] = {}
		end
		for _, e in ipairs(graph.edges) do
			t.ok(graph.nodes[e[1]] and graph.nodes[e[2]], e[1] .. "-" .. e[2])
			table.insert(adj[e[1]], e[2])
			table.insert(adj[e[2]], e[1])
		end
		local seen, queue = { pN = true }, { "pN" }
		while #queue > 0 do
			local n = table.remove(queue)
			for _, m in ipairs(adj[n]) do
				if not seen[m] then
					seen[m] = true
					table.insert(queue, m)
				end
			end
		end
		for name in pairs(graph.nodes) do
			t.ok(seen[name], "se llega a " .. name)
		end
	end)

	t.test("el grafo de paseo no atraviesa los setos ni sale de lo que se pisa", function()
		local graph = Lobby.WALKERS
		local r = Lobby.room("plaza").rect
		local out = 0.75
		for _, e in ipairs(graph.edges) do
			local a, b = graph.nodes[e[1]], graph.nodes[e[2]]
			for k = 0, 40 do
				local gx = a[1] + (b[1] - a[1]) * k / 40
				local gy = a[2] + (b[2] - a[2]) * k / 40
				t.ok(walkable(gx, gy), string.format("%s-%s pisa en %.1f, %.1f", e[1], e[2], gx, gy))
				local onHedge = (math.abs(gy - (r[2] - out)) < 0.3 or math.abs(gy - (r[4] + out)) < 0.3) and gx > r[1] - out and gx < r[3] + out
					or (math.abs(gx - (r[1] - out)) < 0.3 or math.abs(gx - (r[3] + out)) < 0.3) and gy > r[2] - out and gy < r[4] + out
				if onHedge then
					t.ok(Lobby.hedgeGap(gx, gy), string.format("%s-%s cruza el seto por un hueco en %.1f, %.1f", e[1], e[2], gx, gy))
				end
			end
		end
	end)

	--[[
		LA TORRE DEL RITMO: cada salto se puede hacer (ni muy lejos ni muy
		alto para el salto de Roblox, 7.2 de alto) pero no es un paseo, nada
		se pisa con nada, la meta esta donde dice Lobby.parkourGoal, y la
		torre cae fuera del pueblo, sin salas debajo.
	]]
	local HALF = { pad = 2.5, small = 1.5, rest = 3.5, post = 1.5, beam = 0.7, truss = 1 }
	local function stepPos(step)
		local a = math.rad(step[2])
		return Vector3.new(math.sin(a) * step[4], step[3], math.cos(a) * step[4])
	end

	t.test("la torre: todos los saltos se pueden hacer", function()
		local steps = Lobby.PARKOUR_STEPS
		local hardJumps = 0
		for i = 2, #steps do
			local a, b = steps[i - 1], steps[i]
			local pa, pb = stepPos(a), stepPos(b)
			local flat = ((pb - pa) * Vector3.new(1, 0, 1)).Magnitude
			local gap = flat - HALF[a[1]] - HALF[b[1]]
			-- La pasarela es larga: sus puntas quedan a 6.5 del centro.
			if a[1] == "beam" or b[1] == "beam" then
				gap -= 6
			end
			local rise = pb.Y - pa.Y
			t.ok(gap < 9.5, string.format("salto %d: hueco de %.1f", i, gap))
			if b[1] ~= "truss" then
				t.ok(rise <= 5, string.format("salto %d: sube %.1f", i, rise))
			end
			if gap > 4.5 then
				hardJumps += 1
			end
		end
		t.ok(hardJumps >= 8, "no es un paseo: " .. hardJumps .. " saltos largos")
		-- Del ultimo escalon a la meta.
		local last = steps[#steps]
		local p = stepPos(last)
		local toGoal = Vector2.new(p.X, p.Z).Magnitude - 9 - HALF[last[1]]
		t.ok(toGoal < 7 and Lobby.PARKOUR.top + 1.2 - last[3] <= 5.5, "se llega a la meta")
	end)

	t.test("la torre: nada se pisa y hay sitio para la cabeza", function()
		local steps = Lobby.PARKOUR_STEPS
		for i, a in ipairs(steps) do
			for j, b in ipairs(steps) do
				if i < j and b[1] ~= "truss" and a[1] ~= "truss" then
					local pa, pb = stepPos(a), stepPos(b)
					local flat = ((pb - pa) * Vector3.new(1, 0, 1)).Magnitude
					if flat < HALF[a[1]] + HALF[b[1]] + 2 then
						t.ok(math.abs(pb.Y - pa.Y) > 8, string.format("escalones %d y %d", i, j))
					end
				end
			end
			-- Ninguno dentro de la columna (radio 4.5).
			t.ok(a[4] - HALF[a[1]] > 5, "fuera de la columna: " .. i)
		end
	end)

	t.test("la torre: fuera del pueblo, con su meta y su salida", function()
		local tower = model:FindFirstChild("ParkourTower")
		t.ok(tower, "la torre")
		local goal = tower:FindFirstChild("ParkourGoal")
		t.ok(goal and goal:GetAttribute("Trigger") == "parkour")
		t.near((goal.CFrame.Position - Lobby.parkourGoal()).Magnitude, 0, 1)
		t.ok(tower:FindFirstChild("ParkourDown") and tower:FindFirstChild("ParkourStart"))
		local center = Lobby.at(Lobby.PARKOUR.at[1], Lobby.PARKOUR.at[2], 0)
		t.ok((center - Lobby.ORIGIN).Magnitude > Lobby.AVENUE_RADIUS + 15, "pasada la avenida")
		t.no(overSomething(center), "sin sala debajo")
		local start = Lobby.parkourStart().Position
		t.ok((start - center).Magnitude < 30, "la salida junto a la torre")
	end)

	t.test("la pesca: la alfombrilla en la punta del muelle y el corcho en el agua", function()
		local lake = model:FindFirstChild("Garden_lago")
		local mat = lake and lake:FindFirstChild("FishMat")
		t.ok(mat and mat:GetAttribute("Trigger") == "fish", "el disparador de pescar")
		local pier = lake:FindFirstChild("Pier")
		t.ok(pier)
		-- La alfombrilla esta encima del muelle.
		local local_ = pier.CFrame:PointToObjectSpace(mat.CFrame.Position)
		t.ok(math.abs(local_.X) < pier.Size.X / 2 and math.abs(local_.Z) < pier.Size.Z / 2, "sobre el muelle")
		t.near((Lobby.fishSpot() * Vector3.new(1, 0, 1) - mat.CFrame.Position * Vector3.new(1, 0, 1)).Magnitude, 0, 0.5)
		-- El corcho cae dentro del estanque (radio 30) y no sobre el muelle.
		local pond = lake:FindFirstChild("PondCenter")
		local flat = (Lobby.fishWater() - pond.CFrame.Position) * Vector3.new(1, 0, 1)
		t.ok(flat.Magnitude < 25, "en el agua")
		local onPier = pier.CFrame:PointToObjectSpace(Lobby.fishWater())
		t.ok(math.abs(onPier.Z) > pier.Size.Z / 2, "fuera del muelle")
		-- Nada tapa el paso por el muelle hasta la punta.
		for _, part in ipairs(lake:GetDescendants()) do
			if part:IsA("BasePart") and part.CanCollide and part ~= pier and part.Name ~= "Beach" and part.Name ~= "PondBed" then
				local p = pier.CFrame:PointToObjectSpace(part.CFrame.Position)
				local over = math.abs(p.X) < 0.8 and math.abs(p.Z) < pier.Size.Z / 2 and p.Y > 0 and p.Y < 6
				t.no(over, "estorba en el muelle: " .. part.Name)
			end
		end
	end)

	t.test("la academia: el sitio del profe sale de los datos y cae en su pabellon", function()
		local academy = model:FindFirstChild("Academy")
		t.ok(academy, "el pabellon")
		local floor = academy:FindFirstChild("AcademyFloor")
		local spot = Lobby.tutorSpot()
		-- Sobre el suelo del pabellon, mirando a la plaza.
		local rel = floor.CFrame:PointToObjectSpace(spot.Position)
		t.ok(math.abs(rel.X) < floor.Size.X / 2 and math.abs(rel.Z) < floor.Size.Z / 2, "sobre el suelo")
		t.near(rel.Y, floor.Size.Y / 2, 0.1)
		local _, toward = Lobby.academyFrame()
		t.ok(spot.LookVector:Dot(toward) > 0.99, "mira a la plaza")
		-- Y coincide con el ancla que se ve en Studio.
		t.near((academy:FindFirstChild("TutorSpot").CFrame.Position - spot.Position).Magnitude, 0, 0.01)
		-- La pizarra queda a su derecha (para senalarla).
		local board = academy:FindFirstChild("AcademyBoard")
		t.ok(spot.RightVector:Dot(board.CFrame.Position - spot.Position) > 5, "la pizarra a su derecha")
	end)

	t.test("la galeria del Taller: tres pedestales dentro de su sala", function()
		local spots = Lobby.showcaseSpots()
		t.eq(#spots, 3)
		for i, cf in ipairs(spots) do
			t.eq(overSomething(cf.Position), "taller", "pedestal " .. i)
		end
	end)

	t.test("la zona de los mundos: tres portales con su mundo, lejos del pueblo", function()
		local zone = model:FindFirstChild("WorldZone")
		t.ok(zone, "la zona")
		for _, portal in ipairs(Lobby.PORTALS) do
			local pg = zone:FindFirstChild("Portal_" .. portal.id)
			t.ok(pg, portal.id)
			local pad = pg:FindFirstChild("PortalPad")
			t.eq(pad:GetAttribute("Trigger"), "portal")
			t.eq(pad:GetAttribute("World"), portal.id)
			t.ok(require(game:GetService("ReplicatedStorage").DancingLine.Config).themes[portal.id], "el tema existe")
		end
		local center = Lobby.worldZoneFrame().Position
		t.ok((center - Lobby.ORIGIN).Magnitude > Lobby.AVENUE_RADIUS + 20, "pasada la avenida")
	end)

	t.test("las zonas tematicas: ocho, cada sitio en su zona y lejos de lo demas", function()
		local biomes = model:FindFirstChild("Biomes")
		t.ok(biomes, "construidas")
		for _, b in ipairs(Lobby.BIOMES) do
			t.ok(biomes:FindFirstChild("Biome_" .. b.id), b.id)
			local center = Lobby.polar(b.angle, 380)
			t.eq(Lobby.biomeAt(center), b, "el centro de " .. b.id)
		end
		for name, l in pairs(Lobby.LANDMARKS) do
			local p = Lobby.landmark(name)
			local inBiome = Lobby.biomeAt(p)
			t.ok(inBiome and inBiome.id == l[1], name .. " en su zona")
			-- Fuera de los minijuegos, la torre, los portales y el club.
			for _, zone in ipairs(Lobby.ZONES) do
				local zc = Lobby.at(zone.at[1], zone.at[2])
				t.ok(((p - zc) * Vector3.new(1, 0, 1)).Magnitude > zone.radius * Lobby.U + 10, name .. " lejos de una zona del parque")
			end
		end
		-- Las zonas no pisan la pared invisible.
		t.ok(Lobby.BIOME_RING.outer < Lobby.GROUND_RADIUS - 6)
		local rng = Random.new(5)
		for _ = 1, 50 do
			local p = Lobby.biomeSpot("invierno", rng, 8)
			t.eq(Lobby.biomeAt(p).id, "invierno")
		end
	end)

	t.test("el club de juegos de mesa: seis mesas con dos sillas, y la fila 1 del lado del jugador 1", function()
		local club = model:FindFirstChild("BoardClub")
		t.ok(club, "el club")
		t.no(overSomething(Lobby.clubFrame().Position), "sin sala debajo")
		for _, def in ipairs(Lobby.CLUB_TABLES) do
			local tm = club:FindFirstChild("Table_" .. def.id)
			t.ok(tm, def.id)
			local seats = {}
			for _, s in ipairs(tm:GetChildren()) do
				if s.ClassName == "Seat" then
					seats[s:GetAttribute("Side")] = s
				end
			end
			t.ok(seats[1] and seats[2], def.id .. " con sus dos sillas")
			if seats[1] and seats[2] then
				local rows = def.game == "tres" and 3 or def.game == "cuatro" and 6 or 8
				if def.game ~= "cuatro" then
					local near = Lobby.boardCell(def.id, 1, 1).Position
					local far = Lobby.boardCell(def.id, rows, 1).Position
					t.ok((near - seats[1].CFrame.Position).Magnitude < (far - seats[1].CFrame.Position).Magnitude, def.id .. ": fila 1 junto al jugador 1")
				end
			end
		end
	end)

	t.test("los minijuegos del parque se quitaron: sus sitios quedan de césped libre", function()
		-- (19/11/2026) Eco del ritmo, Baldosas locas y Lluvia de notas se
		-- quitaron (el dueño prepara otros); el laberinto ya no estaba
		for _, id in ipairs({ "simon", "tiles", "notes", "maze" }) do
			t.ok(model:FindFirstChild("Game_" .. id) == nil, "sin " .. id)
		end
		-- (19/11/2026) el primero de los nuevos: el Tambor del Compás
		t.ok(model:FindFirstChild("Game_tambor") ~= nil, "la zona del Tambor del Compás")
		-- y el segundo: la Comba de los Golems (donde estaba Baldosas locas)
		t.ok(model:FindFirstChild("Game_comba") ~= nil, "la zona de la Comba")
		local zc = model:FindFirstChild("Zona_CombaGolems", true)
		t.ok(zc and zc:FindFirstChild("Anclas") and zc:FindFirstChild("PadEntrada", true), "la Comba con sus anclas y su entrada")
		local zona = model:FindFirstChild("Zona_TamborCompas", true)
		t.ok(zona and zona:FindFirstChild("Anclas") and zona:FindFirstChild("PadEntrada", true), "con sus anclas y su entrada")
		-- nada construido encima de los sitios reservados (ni árboles ni adornos)
		for _, s in ipairs(Lobby.SITIOS_LIBRES) do
			local c = Lobby.at(s.at[1], s.at[2], 0)
			for _, d in ipairs(model:GetDescendants()) do
				-- (los senderos generales del parque pueden rozarlos: son suelo)
				local suelo = d.Name == "ParkGround" or d.Name == "Path" or d.Name == "PathBed" or d:FindFirstAncestor("Walks") ~= nil
				if d:IsA("BasePart") and d.Transparency < 1 and not suelo then
					local p = d.CFrame.Position
					local flat = Vector3.new(p.X - c.X, 0, p.Z - c.Z).Magnitude
					-- (el centro del sitio: por el borde pasan jardines y senderos de antes)
					if flat < s.radius * Lobby.U * 0.6 and p.Y > -1 and p.Y < 30 then
						t.ok(false, "algo encima de un sitio libre: " .. d:GetFullName())
						break
					end
				end
			end
		end
	end)

	t.test("la Galería de juegos: quince mesas con su juego y dos sillas, dentro de la sala y bajo el terreno", function()
		local G = Lobby.GALERIA
		local gal = model:FindFirstChild("Galeria")
		t.ok(gal ~= nil, "la Galería se construye")
		t.eq(#Lobby.GALERIA_TABLES, 15)
		local hall = Lobby.galeriaFrame()
		for _, def in ipairs(Lobby.GALERIA_TABLES) do
			local tm = gal and gal:FindFirstChild("Table_" .. def.id)
			t.ok(tm ~= nil, "mesa " .. def.id)
			local seats = 0
			for _, s in ipairs(tm and tm:GetChildren() or {}) do
				if s:IsA("Seat") and s:GetAttribute("Table") == def.id then
					seats += 1
				end
			end
			t.eq(seats, 2, def.id .. ": dos sillas")
			-- el tablero entero, dentro de la sala y a la altura de la mesa
			local d = BoardGames.J.DEFS[def.game]
			for _, rc in ipairs({ { 1, 1 }, { d.rows, d.cols }, { 1, d.cols }, { d.rows, 1 } }) do
				local p = Lobby.boardCell(def.id, rc[1], rc[2]).Position
				local loc = hall:PointToObjectSpace(p)
				t.ok(math.abs(loc.X) < G.hallW / 2 - 4 and math.abs(loc.Z) < G.hallD / 2 - 4, def.id .. ": casilla dentro de la sala")
				t.ok(p.Y > G.floor and p.Y < G.floor + 6, def.id .. ": a la altura de la mesa")
			end
		end
		-- la sala, entre el terreno del parque (y = -16) y el disco de seguridad (-40)
		t.ok(G.ceil <= -16.5 and G.floor >= -39, "sala entre el terreno y el disco")
	end)

	t.test("la vida del cliente se arma: nubes, montanas, pocos pajaros y patos", function()
		local life = Lobby.buildLife(Instance.new("Folder"), model)
		local names = {}
		for _, d in ipairs(life:GetChildren()) do
			names[d.Name] = (names[d.Name] or 0) + 1
		end
		t.ok((names.SkyCloud or 0) >= 20, "nubes")
		t.ok((names["Montaña"] or 0) >= 16, "montanas")
		-- (04/11/2026: el cielo iba saturado; quedan dos bandadas, sin el
		-- sol de dibujo ni las lineas lejanas)
		t.ok((names.Bird or 0) >= 6 and (names.Bird or 0) <= 12, "pocos pajaros")
		t.ok((names.Duck or 0) == 5, "patos")
		t.no(names.Sun, "sin el sol de dibujo")
		-- la cúpula de vidrio: un portal en cada puerta de zona
		t.eq(names.Dome, 1, "la cupula")
		local dome = life:FindFirstChild("Dome")
		local doors = 0
		for _, p in ipairs(dome:GetChildren()) do
			if p.Name == "DomeDoorHeader" then
				doors += 1
			end
		end
		t.eq(doors, #Lobby.BIOMES, "un portal por zona")
		life:Destroy()
	end)

	t.test("los tuneles de las lineas: bocas y recorridos en zigzag que no pisan nada", function()
		local paths = Lobby.tunnelPaths()
		t.ok(#paths >= 2, "salen al menos dos tuneles (salen " .. #paths .. ")")
		local group = model:FindFirstChild("Tunnels")
		t.ok(group, "las bocas")
		for i, path in ipairs(paths) do
			t.ok(group:FindFirstChild("TunnelMouth_" .. i .. "A") and group:FindFirstChild("TunnelMouth_" .. i .. "B"), "las dos bocas del tunel " .. i)
			local pts = path.points
			for k = 2, #pts - 1 do
				-- giros de 90 grados, como en el juego
				local a = ((pts[k] - pts[k - 1]) * Vector3.new(1, 0, 1)).Unit
				local b = ((pts[k + 1] - pts[k]) * Vector3.new(1, 0, 1)).Unit
				t.near(a:Dot(b), 0, 0.01)
			end
			for k = 1, #pts - 1 do
				local mid = (pts[k] + pts[k + 1]) / 2
				t.no(overSomething(mid), "el tunel " .. i .. " no pisa ninguna sala")
			end
		end
	end)

	t.test("no es una barbaridad de partes", function()
		local parts = 0
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				parts += 1
			end
		end
		-- El dueño prefiere detalle (el ajuste de graficos de Roblox ayuda),
		-- pero con un techo.
		-- (06/10/2026: subido de 6000 a 8000 con los minijuegos y la zona
		-- de los mundos; con StreamingEnabled cada cliente carga lo cercano.)
		local per = {}
		for _, child in ipairs(model:GetChildren()) do
			local n = 0
			for _, d in ipairs(child:GetDescendants()) do
				if d:IsA("BasePart") then n += 1 end
			end
			per[#per + 1] = child.Name .. "=" .. n
		end
		local biomes = model:FindFirstChild("Biomes")
		for _, child in ipairs(biomes and biomes:GetChildren() or {}) do
			local n = 0
			for _, d in ipairs(child:GetDescendants()) do
				if d:IsA("BasePart") then n += 1 end
			end
			per[#per + 1] = child.Name .. "=" .. n
		end
		-- (07/10/2026: subido a 16000 con las ocho zonas tematicas, el club
		-- y los minijuegos grandes. Lo repartido de las zonas va con poco
		-- detalle y los arboles de alli son de bloques. Si falla, el
		-- mensaje dice cuanto pesa cada parte.)
		-- (09/10/2026: a 26000 con las zonas rehechas como escenas, el seto
		-- con sus puertas y mucha mas vegetacion agrupada; lo repartido usa
		-- detail 1 y los arboles grandes de bloques.)
		-- (03/11/2026: a 27000 con la cabaña de la tienda, los arcos y
		-- guirnaldas de la plaza y las farolas nuevas; el dueño prefiere
		-- detalle.)
		-- (04/11/2026: a 31000 con las copas de los árboles en racimos de
		-- cubos, el Taller y el Pabellón rehechos.)
		-- (04/11/2026, más tarde: a 31500 con el escenario rehecho, los
		-- túneles, las placas y los atriles. Lo que más pesa son las zonas
		-- temáticas, Biomes ~18700: la fase 8 las ordena y lo bajará.)
		-- (04/11/2026, fase 8: las zonas ordenadas, sin flores ni piedras
		-- sueltas: de ~18700 a ~12100; el tope baja a 26000.)
		-- (18/11/2026) la Galería bajo tierra (~1300 piezas, en lugar del
		-- laberinto): en Studio, con el Decor de verdad, el parque da ~26500;
		-- el tope sube a 27000 (el dueño prefiere detalle a ligereza).
		-- (19/11/2026) la Galería más grande, con pilares, cuadros y sillas
		-- trabajadas (~+500 piezas): el tope sube a 27600.
		-- (19/11/2026) + el Tambor del Compás (687 piezas): tope 28 400.
		-- (21/11/2026) los muros entre zonas, con su puerta y los adornos de
		-- cada zona en su cara (~1700 piezas; lo pidió el dueño): tope 30 000.
		-- (21/11/2026) LA VIDA DE LAS ZONAS (BiomasVida: escenas, túneles,
		-- árboles de selva, relleno de los claros; ~+7.300 piezas) y el techo
		-- invisible del seto; lo pidió el dueño ("que cada bioma se sienta vivo
		-- y completo"). Con StreamingEnabled solo llega lo cercano; en móvil,
		-- CalidadGrafica: tope 38 000.
		-- (21/11/2026) + establo, vallas y los prados de hierba (~+1.200): tope 39 000.
		-- (21/11/2026) + los prados de las otras cinco zonas (~+1.300): tope 40 500.
		-- (22/11/2026) LAS ZONAS MÁS LARGAS (de 466 a 596: más peñascos, muros,
		-- bosque del fondo y relleno; ~+3.300) y UN PUEBLITO por zona
		-- (PueblosZonas: plaza, seis casas, mercado, mina con sala bajo tierra;
		-- ~+3.400). Lo pidió el dueño ("si te hace falta espacio, haces más
		-- espacio... no hay excusa de cosas mediocres"). Con StreamingEnabled
		-- solo llega lo cercano; en móvil, CalidadGrafica: tope 55 000 (con las
		-- calles laterales, los vecinos y los campos de las afueras).
		-- (29/11/2026) + LA CAVERNA bajo el parque (~950 piezas de ambiente:
		-- estalactitas, setas, cristales, raíces, faroles, los montacargas; la
		-- cueva es de terreno): tope 56 500. Lo que baja después (minijuegos,
		-- club…) solo cambia de sitio: no suma.
		-- (30/11/2026) + EL ESCENARIO, EL GRAN TECLADO Y EL CALDERÓN de la
		-- historia (Fase 6, paquete de Grok: 2330 piezas): tope 59 000. La
		-- tanda 6 (rendimiento en el móvil) los dibuja solo cuando estás cerca.
		-- (30/11/2026) + LA FASE 7 (Mirador, Muelle, Foso y Cámara del Eco: 2486
		-- piezas, casi todas ocultas hasta que la historia las abre) y la cueva
		-- en obras (~800): tope 62 000.
		t.ok(parts < 62000, tostring(parts) .. " " .. table.concat(per, " "))
	end)
end
