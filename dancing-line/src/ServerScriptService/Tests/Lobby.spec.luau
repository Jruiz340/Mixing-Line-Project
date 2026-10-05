-- Lobby: la plaza grande se arma entera, con sus salas, pasarelas y
-- disparadores, y nada queda fuera de su sitio.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))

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

return function(t)
	local holder = Instance.new("Folder")
	local model = Lobby.build(holder)

	t.test("build: plaza, nueve salas y el tablero de records", function()
		t.ok(model:FindFirstChild("Plaza"))
		local rooms = 0
		for _, child in ipairs(model:GetChildren()) do
			if child.Name:sub(1, 5) == "Room_" then
				rooms += 1
			end
		end
		t.eq(rooms, #Lobby.ROOMS - 1)
		t.ok(model:FindFirstChild("RecordsBoard"), "el tablero central es hijo directo (lo busca el cliente)")
		for _, world in ipairs(Lobby.WORLDS) do
			local room = model:FindFirstChild("Room_" .. world.id)
			t.ok(room and room:GetAttribute("World") == world.id, world.id)
			t.ok(room:FindFirstChild("Board"), "tablero de " .. world.id)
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

	t.test("disparadores: un circulo por nivel y uno por sala que hace algo", function()
		local list = Lobby.triggers(model)
		local kinds = {}
		for _, trig in ipairs(list) do
			kinds[trig.kind] = (kinds[trig.kind] or 0) + 1
			t.ok(overSomething(trig.center), "disparador sobre una isla: " .. trig.id)
			if trig.kind == "level" then
				t.ok(trig.levelId and trig.world, "el circulo sabe su nivel y su mundo")
			end
		end
		local levels = 0
		for _, world in ipairs(Lobby.WORLDS) do
			levels += math.min(Lobby.levelCount(world.id), Lobby.SLOTS)
		end
		-- Y el tutorial, en el centro de la plaza.
		levels += math.min(Lobby.levelCount("tutorial"), 1)
		t.eq(kinds.level or 0, levels)
		for _, kind in ipairs({ "shop", "music", "daily", "community", "chest" }) do
			t.eq(kinds[kind], 1, kind)
		end
	end)

	t.test("se aparece sobre la plaza, y al volver de un mundo dentro de su sala", function()
		t.eq(overSomething(Lobby.spawnFrame(nil).Position), "plaza")
		for _, world in ipairs(Lobby.WORLDS) do
			t.eq(overSomething(Lobby.spawnFrame(world.id).Position), world.id)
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

	t.test("los pedestales caen dentro de su sala", function()
		for _, world in ipairs(Lobby.WORLDS) do
			for _, spot in ipairs(Lobby.pedestalSpots(Lobby.room(world.id))) do
				t.eq(overSomething(spot.at), world.id)
				t.eq(overSomething(spot.pad), world.id)
			end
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

	t.test("no es una barbaridad de partes", function()
		local parts = 0
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				parts += 1
			end
		end
		t.ok(parts < 3500, tostring(parts))
	end)
end
