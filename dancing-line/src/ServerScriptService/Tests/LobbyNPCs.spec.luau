--[[
	LobbyNPCs: los amigos que pasean por el parque. Lo que se puede probar
	sin Roblox: que encuentran camino entre cualquier par de sitios, que el
	consejo no se repite seguido, y que un NPC de verdad (un noob) pasea un
	rato sin salirse del grafo y pasando por varios sitios.
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))
local LobbyNPCs = require(game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts"):WaitForChild("LobbyNPCs"))

return function(t)
	t.test("hay camino entre cualquier par de sitios", function()
		local stops = LobbyNPCs.stops(Lobby.WALKERS)
		t.ok(#stops >= 8, "sitios donde pararse")
		for _, a in ipairs(stops) do
			for _, b in ipairs(stops) do
				local path = LobbyNPCs.route(Lobby.WALKERS, a, b)
				t.ok(path and path[1] == a and path[#path] == b, a .. " -> " .. b)
			end
		end
	end)

	t.test("los consejos: muchos, y nunca el mismo dos veces seguidas", function()
		t.ok(#LobbyNPCs.TIPS >= 15)
		local rng = Random.new(3)
		local last
		for _ = 1, 50 do
			local text, index = LobbyNPCs.tip(rng, last)
			t.ok(typeof(text) == "string" and #text > 10)
			t.ok(index ~= last, "no repite")
			last = index
		end
	end)

	t.test("los pies en el suelo: la altura de la raiz sale del Humanoid, no de la caja", function()
		local Scenery = require(Modules:WaitForChild("Scenery"))
		local humanoid = Instance.new("Humanoid")
		local root = Instance.new("Part")
		root.Size = Vector3.new(2, 2, 1)
		humanoid.RigType = Enum.HumanoidRigType.R15
		humanoid.HipHeight = 2.2
		t.near(Scenery.rootHeight(humanoid, root), 3.2, 1e-6, "R15: HipHeight y media raiz")
		humanoid.RigType = Enum.HumanoidRigType.R6
		t.near(Scenery.rootHeight(humanoid, root), 3, 1e-6, "R6: piernas de 2 y media raiz")
	end)

	t.test("un NPC pasea: va de sitio en sitio sin salirse de las calles", function()
		local folder = Instance.new("Folder")
		local body = LobbyNPCs.noob(folder)
		local graph = Lobby.WALKERS
		local start = "pS"
		local npc = {
			body = body, rng = Random.new(11), at = start, state = "idle",
			pos = Lobby.at(graph.nodes[start][1], graph.nodes[start][2], 0),
			yaw = 0, targetYaw = 0, idleUntil = 0, speed = LobbyNPCs.WALK_SPEED,
			lane = 0.8, jitter = Vector3.new(1, 0, -1), phase = 0,
		}
		local self = { npcs = { npc } }
		local visited = {}
		local now = 0
		local maxFromNode = 0
		for _ = 1, 3000 do
			now += 0.1
			LobbyNPCs.step(self, npc, 0.1, now)
			visited[npc.at] = true
			-- Nunca lejos del grafo: cerca de algun tramo.
			local gx, gy = (npc.pos.X - Lobby.ORIGIN.X) / Lobby.U + 20, (npc.pos.Z - Lobby.ORIGIN.Z) / Lobby.U + 20
			local best = math.huge
			for _, e in ipairs(graph.edges) do
				local a, b = graph.nodes[e[1]], graph.nodes[e[2]]
				local A, B, P = Vector2.new(a[1], a[2]), Vector2.new(b[1], b[2]), Vector2.new(gx, gy)
				local AB = B - A
				local k = math.clamp((P - A):Dot(AB) / AB:Dot(AB), 0, 1)
				best = math.min(best, (P - (A + AB * k)).Magnitude)
			end
			maxFromNode = math.max(maxFromNode, best)
		end
		local stops = 0
		for name in pairs(visited) do
			if graph.nodes[name].stop then
				stops += 1
			end
		end
		t.ok(stops >= 3, "paso por varios sitios: " .. stops)
		t.ok(maxFromNode < 0.75, string.format("se aparto %.2f celdas del camino", maxFromNode))
		t.near(npc.pos.Y, Lobby.ORIGIN.Y, 1e-6, "con los pies en el suelo")
	end)

	--[[
		VAN Y VIENEN: hay mas amigos que los que pasean; salen por la puerta
		de la roca, visitan unos sitios y vuelven a entrar, y sale otro.
	]]
	t.test("a quien le toca: el siguiente que no esta paseando, dando la vuelta", function()
		local pool = { { name = "a" }, { name = "b" }, { name = "c" } }
		local entry, i = LobbyNPCs.nextEntry(pool, 0, {})
		t.eq(entry.name, "a")
		entry, i = LobbyNPCs.nextEntry(pool, i, { b = true })
		t.eq(entry.name, "c", "salta al que ya pasea")
		entry = LobbyNPCs.nextEntry(pool, i, {})
		t.eq(entry.name, "a", "y da la vuelta")
		t.no(LobbyNPCs.nextEntry(pool, 0, { a = true, b = true, c = true }), "si pasean todos, nadie")
		t.eq(LobbyNPCs.target(12), LobbyNPCs.MAX, "con muchos, el maximo")
		t.eq(LobbyNPCs.target(3), 2, "siempre uno menos que los que hay, para que varien")
		t.eq(LobbyNPCs.target(1), 1)
	end)

	t.test("un amigo sale de la roca, visita sus sitios y vuelve a entrar", function()
		local body = LobbyNPCs.noob(Instance.new("Folder"))
		local graph = Lobby.WALKERS
		local door = Lobby.doorway()
		local npc = {
			body = body, rng = Random.new(5), at = "puerta", state = "exiting", pos = door,
			yaw = 0, targetYaw = 0, idleUntil = 0, speed = LobbyNPCs.WALK_SPEED,
			lane = 0.5, jitter = Vector3.new(1, 0, 1), phase = 0, visits = 2,
		}
		local opened = 0
		local self = { npcs = { npc }, openDoor = function()
			opened += 1
		end }
		local seen, now = {}, 0
		for _ = 1, 6000 do
			now += 0.1
			LobbyNPCs.step(self, npc, 0.1, now)
			seen[npc.state] = true
			if npc.state == "gone" then
				break
			end
		end
		t.ok(seen.walk and seen.idle, "paseo")
		t.eq(npc.state, "gone", "y volvio a entrar")
		t.ok(opened > 0, "abriendo la puerta al llegar")
		t.ok((npc.pos - door).Magnitude < 0.2, "por la puerta de la roca")
		t.ok(graph.nodes.puerta, "la puerta esta en el grafo")
	end)
end
