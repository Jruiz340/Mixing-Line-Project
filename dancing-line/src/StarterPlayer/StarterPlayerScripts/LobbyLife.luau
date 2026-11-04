--[[
	LA VIDA DEL PARQUE, en el cliente (06/10/2026). Todo esto solo adorna y
	cada uno lo ve en su maquina: no gasta nada del servidor ni de la red.

	  - CESPED QUE SE MECE: mechones de tres briznas, flores, treboles y
	    piedrecitas repartidos por el parque (donde no hay nada: freeSpot).
	    Los cercanos se mecen con el viento, que va en rafagas.
	  - HOJAS QUE CAEN de los arboles cercanos, balanceandose y girando
	    (petalos rosas de los cerezos), y se apagan al llegar al suelo.
	  - VIENTO: remolinos de lineas blancas que cruzan el aire de vez en
	    cuando, como en los dibujos.
	  - ANIMALES con el estilo de Dancing Line (bloques): conejos que
	    saltan, zorros, ciervos y pollitos. Pasean de un sitio libre a otro,
	    se paran, miran y siguen.

	Todo lo cercano se mueve; lo lejano se queda quieto (rinde mejor).
]]

local RunService = game:GetService("RunService")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))

local LobbyLife = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

-- El viento: hacia donde sopla y lo fuerte que va (rafagas).
LobbyLife.WIND = Vector3.new(1, 0, 0.35).Unit
local function gust(t)
	return 0.55 + 0.45 * math.max(0, math.sin(t * 0.35)) ^ 2
end

local function piece(parent, size, color, material)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Size = size
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

----------------------------------------------------------------------
-- Cesped, flores y detalles
----------------------------------------------------------------------

-- 03/11/2026: hierba y flores en tonos más naturales (antes chillones).
local BLADES = { rgb(112, 160, 86), rgb(126, 172, 94), rgb(100, 148, 78), rgb(138, 180, 100) }
local PETALS = { rgb(214, 120, 140), rgb(232, 196, 96), rgb(170, 150, 210), rgb(240, 232, 214), rgb(120, 160, 200), rgb(222, 150, 100) }

-- Un sitio libre del parque al azar, entre dos radios desde el centro.
local function spot(rng, r0, r1)
	for _ = 1, 30 do
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(r0, r1)
		local p = Lobby.ORIGIN + Vector3.new(math.cos(a) * r, Lobby.GRASS_TOP, math.sin(a) * r)
		if Lobby.freeSpot(p) then
			return p
		end
	end
	return nil
end

local function buildGrass(folder, rng, sway)
	-- Mechones: tres briznas en abanico.
	for _ = 1, 320 do
		local p = spot(rng, 18, 210)
		if p then
			local tuft = { base = p, blades = {}, phase = rng:NextNumber(0, math.pi * 2) }
			for b = 1, 3 do
				local h = rng:NextNumber(1, 2.1)
				local blade = piece(folder, Vector3.new(0.16, h, 0.42), BLADES[rng:NextInteger(1, #BLADES)], Enum.Material.Grass)
				blade.Name = "Brizna"
				local yaw = (b - 2) * 0.55 + rng:NextNumber(-0.2, 0.2)
				local lean = (b - 2) * 0.22
				table.insert(tuft.blades, { part = blade, h = h, yaw = yaw, lean = lean })
			end
			table.insert(sway, tuft)
		end
	end
	-- Flores sueltas: tallo y flor.
	for _ = 1, 110 do
		local p = spot(rng, 18, 200)
		if p then
			local h = rng:NextNumber(0.8, 1.4)
			local stem = piece(folder, Vector3.new(0.1, h, 0.1), rgb(84, 156, 88))
			stem.CFrame = CFrame.new(p + Vector3.new(0, h / 2, 0))
			local bloom = piece(folder, Vector3.new(0.55, 0.3, 0.55), PETALS[rng:NextInteger(1, #PETALS)])
			bloom.Shape = Enum.PartType.Cylinder
			bloom.CFrame = CFrame.new(p + Vector3.new(0, h + 0.1, 0)) * CFrame.Angles(0, 0, math.rad(90))
			local heart = piece(folder, Vector3.new(0.22, 0.22, 0.22), rgb(255, 214, 70))
			heart.Shape = Enum.PartType.Ball
			heart.CFrame = CFrame.new(p + Vector3.new(0, h + 0.22, 0))
		end
	end
	-- Treboles (tres hojitas redondas) y piedrecitas.
	for _ = 1, 90 do
		local p = spot(rng, 18, 200)
		if p then
			for k = 0, 2 do
				local a = k / 3 * math.pi * 2
				local leaf = piece(folder, Vector3.new(0.08, 0.5, 0.5), rgb(86, 160, 78))
				leaf.Shape = Enum.PartType.Cylinder
				leaf.CFrame = CFrame.new(p + Vector3.new(math.cos(a) * 0.25, 0.08, math.sin(a) * 0.25)) * CFrame.Angles(0, 0, math.rad(90))
			end
		end
	end
	for _ = 1, 70 do
		local p = spot(rng, 18, 200)
		if p then
			local s = rng:NextNumber(0.4, 1)
			local stone = piece(folder, Vector3.new(s, s * 0.5, s * 0.8), rgb(186, 184, 180):Lerp(rgb(150, 150, 146), rng:NextNumber()))
			stone.CFrame = CFrame.new(p + Vector3.new(0, s * 0.2, 0)) * CFrame.Angles(0, rng:NextNumber(0, 6), rng:NextNumber(-0.2, 0.2))
		end
	end
end

local function placeTuft(tuft, t, strength)
	local wave = math.sin(t * 2.2 + tuft.phase + (tuft.base.X + tuft.base.Z) * 0.05)
	local bend = (0.12 + 0.18 * strength) * wave
	for _, b in ipairs(tuft.blades) do
		local cf = CFrame.new(tuft.base) * CFrame.Angles(0, b.yaw, 0) * CFrame.Angles(0, 0, b.lean + bend)
		b.part.CFrame = cf * CFrame.new(0, b.h / 2, 0)
	end
end

----------------------------------------------------------------------
-- Hojas
----------------------------------------------------------------------

local TREES = { roble = "verde", abedul = "amarilla", sauce = "verde", pino = "verde", arbol_cubos = "verde", cerezo = "rosa", arbol_otono = "naranja", roble_frutal = "verde" }
local LEAF_COLORS = {
	naranja = { rgb(236, 120, 50), rgb(214, 80, 50), rgb(244, 170, 60), rgb(190, 90, 40) },
	verde = { rgb(120, 190, 90), rgb(150, 206, 96), rgb(214, 196, 80) },
	amarilla = { rgb(240, 214, 90), rgb(232, 170, 70), rgb(200, 210, 90) },
	rosa = { rgb(255, 186, 214), rgb(255, 214, 230), rgb(255, 160, 196) },
}

----------------------------------------------------------------------
-- Animales
----------------------------------------------------------------------

--[[
	Cada animal es un modelo de bloques con su "pivote" en el suelo, entre
	las patas, mirando a -Z. legs: las patas que se mueven al andar.
	hop: si va a saltitos (conejo, pollito).
]]
local SPECIES = {
	conejo = { speed = 7, hop = 1.1, hopRate = 6, build = function(m)
		local fur = rgb(246, 244, 240)
		local body = piece(m, Vector3.new(1.3, 1.1, 1.8), fur)
		body.CFrame = CFrame.new(0, 0.75, 0.1)
		local head = piece(m, Vector3.new(0.95, 0.9, 0.9), fur)
		head.CFrame = CFrame.new(0, 1.35, -0.95)
		for _, x in ipairs({ -0.22, 0.22 }) do
			local ear = piece(m, Vector3.new(0.22, 1.1, 0.34), fur)
			ear.CFrame = CFrame.new(x, 2.25, -0.95) * CFrame.Angles(0.1, 0, x)
			local inner = piece(m, Vector3.new(0.1, 0.8, 0.2), rgb(255, 180, 196))
			inner.CFrame = ear.CFrame * CFrame.new(0, 0, -0.08)
			local eye = piece(m, Vector3.new(0.14, 0.18, 0.05), rgb(40, 36, 50))
			eye.CFrame = CFrame.new(x * 1.3, 1.45, -1.42)
		end
		local tail = piece(m, Vector3.new(0.5, 0.5, 0.5), rgb(255, 255, 255))
		tail.Shape = Enum.PartType.Ball
		tail.CFrame = CFrame.new(0, 0.85, 1.05)
		local nose = piece(m, Vector3.new(0.16, 0.12, 0.06), rgb(255, 140, 170))
		nose.CFrame = CFrame.new(0, 1.28, -1.42)
		return {}
	end },
	pollito = { speed = 3.5, hop = 0.35, hopRate = 9, build = function(m)
		local yellow = rgb(255, 222, 80)
		local body = piece(m, Vector3.new(0.9, 0.9, 0.9), yellow)
		body.Shape = Enum.PartType.Ball
		body.CFrame = CFrame.new(0, 0.6, 0)
		local head = piece(m, Vector3.new(0.6, 0.6, 0.6), yellow)
		head.Shape = Enum.PartType.Ball
		head.CFrame = CFrame.new(0, 1.15, -0.25)
		local beak = piece(m, Vector3.new(0.2, 0.14, 0.24), rgb(255, 150, 40))
		beak.CFrame = CFrame.new(0, 1.12, -0.6)
		for _, x in ipairs({ -0.15, 0.15 }) do
			local eye = piece(m, Vector3.new(0.08, 0.1, 0.04), rgb(40, 36, 50))
			eye.CFrame = CFrame.new(x, 1.22, -0.53)
		end
		return {}
	end },
	zorro = { speed = 9, build = function(m)
		local orange = rgb(240, 132, 60)
		local body = piece(m, Vector3.new(1.1, 1, 2.4), orange)
		body.CFrame = CFrame.new(0, 1.3, 0)
		local head = piece(m, Vector3.new(1, 0.9, 0.9), orange)
		head.CFrame = CFrame.new(0, 1.75, -1.5)
		local snout = piece(m, Vector3.new(0.5, 0.4, 0.6), rgb(250, 246, 240))
		snout.CFrame = CFrame.new(0, 1.55, -2.1)
		local nose = piece(m, Vector3.new(0.18, 0.16, 0.1), rgb(40, 36, 50))
		nose.CFrame = CFrame.new(0, 1.62, -2.42)
		for _, x in ipairs({ -0.3, 0.3 }) do
			local ear = piece(m, Vector3.new(0.3, 0.5, 0.2), orange)
			ear.CFrame = CFrame.new(x, 2.4, -1.45)
			local eye = piece(m, Vector3.new(0.12, 0.12, 0.05), rgb(40, 36, 50))
			eye.CFrame = CFrame.new(x * 0.8, 1.9, -1.97)
		end
		local tail = piece(m, Vector3.new(0.6, 0.6, 1.6), orange)
		tail.CFrame = CFrame.new(0, 1.5, 1.8) * CFrame.Angles(0.4, 0, 0)
		local tip = piece(m, Vector3.new(0.62, 0.62, 0.5), rgb(255, 255, 255))
		tip.CFrame = tail.CFrame * CFrame.new(0, 0, 0.8)
		local legs = {}
		for _, at in ipairs({ { -0.35, -0.8 }, { 0.35, -0.8 }, { -0.35, 0.8 }, { 0.35, 0.8 } }) do
			local leg = piece(m, Vector3.new(0.28, 0.85, 0.28), rgb(60, 44, 40))
			leg.CFrame = CFrame.new(at[1], 0.42, at[2])
			table.insert(legs, leg)
		end
		return legs
	end },
	ciervo = { speed = 6, build = function(m)
		local brown = rgb(176, 124, 80)
		local body = piece(m, Vector3.new(1.4, 1.3, 3), brown)
		body.CFrame = CFrame.new(0, 2.3, 0)
		local belly = piece(m, Vector3.new(1.2, 0.3, 2.4), rgb(240, 226, 206))
		belly.CFrame = CFrame.new(0, 1.62, 0)
		local neck = piece(m, Vector3.new(0.6, 1.4, 0.6), brown)
		neck.CFrame = CFrame.new(0, 3.2, -1.3) * CFrame.Angles(-0.4, 0, 0)
		local head = piece(m, Vector3.new(0.75, 0.75, 1.1), brown)
		head.CFrame = CFrame.new(0, 3.95, -1.8)
		local nose = piece(m, Vector3.new(0.3, 0.25, 0.1), rgb(40, 36, 50))
		nose.CFrame = CFrame.new(0, 3.85, -2.38)
		for _, x in ipairs({ -1, 1 }) do
			local antler = piece(m, Vector3.new(0.14, 1.2, 0.14), rgb(236, 220, 190))
			antler.CFrame = CFrame.new(x * 0.28, 4.75, -1.7) * CFrame.Angles(0, 0, -x * 0.35)
			local branch = piece(m, Vector3.new(0.12, 0.6, 0.12), rgb(236, 220, 190))
			branch.CFrame = antler.CFrame * CFrame.new(0, 0.2, 0) * CFrame.Angles(0.8, 0, 0) * CFrame.new(0, 0.3, 0)
			local eye = piece(m, Vector3.new(0.1, 0.12, 0.05), rgb(40, 36, 50))
			eye.CFrame = CFrame.new(x * 0.3, 4.05, -2.3)
		end
		local tail = piece(m, Vector3.new(0.35, 0.45, 0.3), rgb(250, 250, 250))
		tail.CFrame = CFrame.new(0, 2.7, 1.55)
		local legs = {}
		for _, at in ipairs({ { -0.45, -1.1 }, { 0.45, -1.1 }, { -0.45, 1.1 }, { 0.45, 1.1 } }) do
			local leg = piece(m, Vector3.new(0.3, 1.7, 0.3), rgb(150, 104, 66))
			leg.CFrame = CFrame.new(at[1], 0.85, at[2])
			table.insert(legs, leg)
		end
		return legs
	end },
}
LobbyLife.SPECIES = SPECIES

local function makeAnimal(folder, kind)
	local def = SPECIES[kind]
	local model = Instance.new("Model")
	model.Name = "Animal_" .. kind
	local legs = def.build(model)
	model.WorldPivot = CFrame.new()
	model.Parent = folder
	local rest = {}
	for _, p in ipairs(model:GetChildren()) do
		if p:IsA("BasePart") then
			rest[p] = p.CFrame
		end
	end
	return { model = model, def = def, legs = legs, rest = rest, kind = kind }
end

-- Si se puede ir en linea recta de a a b sin pisar nada (sala, calle, lago).
local function clearWay(a, b)
	for k = 1, 6 do
		if not Lobby.freeSpot(a:Lerp(b, k / 6)) then
			return false
		end
	end
	return true
end

local function placeAnimal(a, pos, yaw, t)
	local cf = CFrame.new(pos) * CFrame.Angles(0, yaw, 0)
	local moving = a.state == "walk"
	local lift = 0
	if a.def.hop and moving then
		lift = math.abs(math.sin(t * a.def.hopRate)) * a.def.hop
	end
	for p, rest in pairs(a.rest) do
		local local_ = rest
		if moving and table.find(a.legs, p) then
			local i = table.find(a.legs, p)
			local swing = math.sin(t * 10 + (i % 2 == 0 and math.pi or 0) + (i > 2 and math.pi or 0)) * 0.5
			-- La pata gira desde arriba (la cadera), no desde su centro.
			local top = rest * CFrame.new(0, p.Size.Y / 2, 0)
			local_ = top * CFrame.Angles(swing, 0, 0) * CFrame.new(0, -p.Size.Y / 2, 0)
		end
		p.CFrame = cf * CFrame.new(0, lift, 0) * local_
	end
end

LobbyLife.makeAnimal = makeAnimal
LobbyLife.placeAnimal = placeAnimal

----------------------------------------------------------------------
-- Arrancar
----------------------------------------------------------------------

function LobbyLife.start(lobbyModel)
	local self = { running = true }
	local folder = Instance.new("Folder")
	folder.Name = "LobbyLifeExtra"
	folder.Parent = workspace
	self.folder = folder
	local rng = Random.new(606)
	local camera = workspace.CurrentCamera

	local sway = {}
	buildGrass(folder, rng, sway)
	for _, tuft in ipairs(sway) do
		placeTuft(tuft, 0, 0)
	end

	-- Los arboles (de la plaza construida; con streaming, los que lleguen).
	local trees = {}
	local function addTree(m)
		local kind = m:IsA("Model") and m:GetAttribute("Decor")
		if kind and TREES[kind] then
			local ok, cf, size = pcall(function()
				return m:GetBoundingBox()
			end)
			if ok then
				table.insert(trees, { at = cf.Position, size = size, colors = LEAF_COLORS[TREES[kind]] })
			end
		end
	end
	if lobbyModel then
		for _, d in ipairs(lobbyModel:GetDescendants()) do
			addTree(d)
		end
		lobbyModel.DescendantAdded:Connect(function(d)
			task.defer(addTree, d)
		end)
	end

	-- Hojas: un monton fijo que se recicla.
	local leaves = {}
	for i = 1, 46 do
		local leaf = piece(folder, Vector3.new(0.6, 0.06, 0.42), rgb(140, 200, 90))
		leaf.Transparency = 1
		leaves[i] = { part = leaf, alive = false }
	end
	local function spawnLeaf(leaf, near)
		local candidates = {}
		for _, tr in ipairs(trees) do
			if (tr.at - near).Magnitude < 110 then
				table.insert(candidates, tr)
			end
		end
		if #candidates == 0 then
			return
		end
		local tr = candidates[rng:NextInteger(1, #candidates)]
		local r = math.max(tr.size.X, tr.size.Z) * 0.35
		local a = rng:NextNumber(0, math.pi * 2)
		leaf.from = tr.at + Vector3.new(math.cos(a) * r, tr.size.Y * rng:NextNumber(0.05, 0.4), math.sin(a) * r)
		leaf.ground = Lobby.GRASS_TOP + 0.05
		leaf.t0 = os.clock()
		leaf.fall = rng:NextNumber(1.6, 2.6)
		leaf.phase = rng:NextNumber(0, math.pi * 2)
		leaf.part.Color = tr.colors[rng:NextInteger(1, #tr.colors)]
		leaf.part.Transparency = 0
		leaf.alive = true
	end

	-- Viento: remolinos con estela.
	local swirls = {}
	for i = 1, 5 do
		local p = piece(folder, Vector3.new(0.2, 0.2, 0.2), rgb(255, 255, 255))
		p.Transparency = 1
		local a0 = Instance.new("Attachment")
		a0.Position = Vector3.new(0, 0.08, 0)
		a0.Parent = p
		local a1 = Instance.new("Attachment")
		a1.Position = Vector3.new(0, -0.08, 0)
		a1.Parent = p
		local trail = Instance.new("Trail")
		trail.Attachment0, trail.Attachment1 = a0, a1
		trail.Lifetime = 0.9
		trail.WidthScale = NumberSequence.new(1, 0)
		trail.Transparency = NumberSequence.new(0.35, 1)
		trail.Color = ColorSequence.new(Color3.new(1, 1, 1))
		trail.FaceCamera = true
		trail.LightEmission = 0.4
		trail.Enabled = false
		trail.Parent = p
		swirls[i] = { part = p, trail = trail, alive = false, delay = i * 1.3 }
	end

	-- Animales.
	local animals = {}
	-- (08/10/2026: los animales del parque los pone ahora LobbyFauna, con
	-- todo su detalle y sus reacciones; aqui ya no sale ninguno.)
	for kind, count in pairs({ conejo = 0, pollito = 0, zorro = 0, ciervo = 0 }) do
		for _ = 1, count do
			local a = makeAnimal(folder, kind)
			a.pos = spot(rng, 40, 175) or Lobby.ORIGIN
			a.yaw = rng:NextNumber(0, math.pi * 2)
			a.state = "idle"
			a.until_ = os.clock() + rng:NextNumber(0, 3)
			table.insert(animals, a)
			placeAnimal(a, a.pos, a.yaw, 0)
		end
	end

	local lastGrass = 0
	self.connection = RunService.Heartbeat:Connect(function(dt)
		if self.paused then
			return
		end
		local now = os.clock()
		local eye = camera.CFrame.Position
		local strength = gust(now)

		-- Cesped cercano, 20 veces por segundo.
		if now - lastGrass > 0.05 then
			lastGrass = now
			for _, tuft in ipairs(sway) do
				local d = tuft.base - eye
				if d.X * d.X + d.Z * d.Z < 90 * 90 then
					placeTuft(tuft, now, strength)
				end
			end
		end

		-- Hojas.
		for _, leaf in ipairs(leaves) do
			if not leaf.alive then
				if rng:NextNumber() < dt * 0.6 then
					spawnLeaf(leaf, eye)
				end
			else
				local age = now - leaf.t0
				local drop = age * leaf.fall
				local y = math.max(leaf.from.Y - drop, leaf.ground)
				local drift = LobbyLife.WIND * (age * 2.2 * strength) + Vector3.new(math.sin(age * 2 + leaf.phase) * 1.4, 0, math.cos(age * 1.6 + leaf.phase) * 0.8)
				local pos = Vector3.new(leaf.from.X, y, leaf.from.Z) + drift
				leaf.part.CFrame = CFrame.new(pos) * CFrame.Angles(math.sin(age * 3 + leaf.phase) * 0.8, age * 1.5, math.cos(age * 2.5) * 0.6)
				if y <= leaf.ground then
					leaf.part.Transparency = math.clamp(leaf.part.Transparency + dt * 0.7, 0, 1)
					if leaf.part.Transparency >= 1 then
						leaf.alive = false
					end
				end
			end
		end

		-- Remolinos de viento, cerca de quien mira.
		for _, s in ipairs(swirls) do
			if not s.alive then
				s.delay -= dt
				if s.delay <= 0 and strength > 0.7 then
					s.alive = true
					s.t0 = now
					local side = Vector3.new(-LobbyLife.WIND.Z, 0, LobbyLife.WIND.X)
					s.from = eye + side * rng:NextNumber(-30, 30) - LobbyLife.WIND * 25 + Vector3.new(0, rng:NextNumber(-6, 2), 0)
					s.radius = rng:NextNumber(1.2, 2.4)
					s.trail.Enabled = true
				end
			else
				local age = now - s.t0
				local loop = age * 6
				local pos = s.from + LobbyLife.WIND * (age * 22) + Vector3.new(0, math.sin(loop) * s.radius, 0) + Vector3.new(-LobbyLife.WIND.Z, 0, LobbyLife.WIND.X) * (math.cos(loop) * s.radius)
				s.part.CFrame = CFrame.new(pos)
				if age > 2.4 then
					s.alive = false
					s.trail.Enabled = false
					s.delay = rng:NextNumber(1.5, 5)
				end
			end
		end

		-- Animales.
		for _, a in ipairs(animals) do
			if a.state == "idle" then
				if now >= a.until_ then
					local target = nil
					for _ = 1, 6 do
						local ang = rng:NextNumber(0, math.pi * 2)
						local dist = rng:NextNumber(8, 26)
						local p = a.pos + Vector3.new(math.cos(ang) * dist, 0, math.sin(ang) * dist)
						if ((p - Lobby.ORIGIN) * Vector3.new(1, 0, 1)).Magnitude < 180 and Lobby.freeSpot(p) and clearWay(a.pos, p) then
							target = p
							break
						end
					end
					if target then
						a.target = target
						a.state = "walk"
					else
						a.until_ = now + 2
					end
				end
			elseif a.state == "walk" then
				local to = a.target - a.pos
				local flat = Vector3.new(to.X, 0, to.Z)
				if flat.Magnitude < 0.5 then
					a.state = "idle"
					a.until_ = now + rng:NextNumber(2, 6)
				else
					local want = math.atan2(-flat.X, -flat.Z)
					local diff = (want - a.yaw + math.pi) % (2 * math.pi) - math.pi
					a.yaw += diff * math.min(1, dt * 6)
					local stepLen = math.min(flat.Magnitude, a.def.speed * dt)
					a.pos += flat.Unit * stepLen
				end
			end
			local d = a.pos - eye
			if d.X * d.X + d.Z * d.Z < 160 * 160 then
				placeAnimal(a, Vector3.new(a.pos.X, Lobby.GRASS_TOP, a.pos.Z), a.yaw, now)
			end
		end
	end)

	-- Los animales de las zonas tematicas (LobbyFauna), aparte.
	local okFauna, fauna = pcall(function()
		return require(script.Parent:WaitForChild("LobbyFauna")).start()
	end)
	if okFauna then
		self.fauna = fauna
	else
		warn("LobbyFauna: " .. tostring(fauna))
	end

	-- Mientras se juega un nivel, todo esto se quita y se para.
	function self.setActive(on)
		self.paused = not on
		folder.Parent = on and workspace or nil
		if self.fauna then
			self.fauna.setActive(on)
		end
	end

	return self
end

return LobbyLife
