--[[
	LobbyNPCs
	Los amigos que pasean por el parque (pedido del dueño, 05/10/2026).
	Cada jugador ve a unos cuantos de SUS amigos de Roblox (LobbyService los
	arma y se los deja solo a el, en su PlayerGui) paseando de un sitio a
	otro por las calles y los senderos (el grafo de Lobby.WALKERS), sin
	prisa: andan, se paran un rato donde hay algo que ver (la tienda, la
	pista, el lago...), miran alrededor y siguen. Si les hablas (el aviso
	"Hablar" al acercarte), se paran, te miran, te saludan y te dan un
	consejo del juego.

	VAN Y VIENEN: hay mas amigos preparados que los que pasean a la vez.
	Cada uno visita unos cuantos sitios y vuelve a la roca de la puerta
	(Lobby.DOOR): la puerta se abre, entra y desaparece. Al rato sale otro,
	empezando por los que aun no se han visto. Asi no son siempre los
	mismos.

	Todo es local: los demas jugadores no los ven ni chocan con ellos. Sin
	amigos (o en Studio sin acceso a la API), pasean unos noobs.

	    local npcs = LobbyNPCs.start()
	    npcs:stop()
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))
local Scenery = require(Modules:WaitForChild("Scenery"))

local LobbyNPCs = {}

-- Los consejos: cortos, utiles y en el tono del juego.
LobbyNPCs.TIPS = {
	"¡Toca justo en el golpe de la música! La línea gira en ese instante.",
	"En el aire no se puede girar: espera a aterrizar.",
	"Si te sales del suelo no mueres al momento: a veces caes en otra plataforma.",
	"Las coronas y las cajas con corazón son checkpoints. Si mueres, sigues desde ahí.",
	"Los diamantes no hacen falta para ganar, pero dan notas y logros.",
	"¿Sientes la música desfasada? Calibra el ritmo en tu Perfil.",
	"Con las notas que ganas jugando te compras líneas, estelas y adornos en la Tienda.",
	"Abre el cofre de la plaza cada día: si no faltas, la racha da más.",
	"El Desafío diario cambia cada día. ¡Mira la tabla de los mejores!",
	"La guía de flechas (G) te enseña dónde tocar. Quítala cuando te lo sepas.",
	"Hay giros que deciden el lado: si tocas dentro de su zona, giras hacia donde marcan.",
	"No pienses tanto: sigue el ritmo con la cabeza y los dedos van solos.",
	"En el Escenario puedes escuchar las canciones del juego.",
	"Los tres mejores del Salón de la fama tienen estatua. ¿Serás tú?",
	"Un impulso te lanza hacia arriba: mira bien dónde vas a caer.",
	"Pruébate una línea en la vista previa de la Tienda antes de comprarla.",
	"¿Quieres bailar? Usa los emotes de Roblox, como /e dance en el chat.",
	"En el Escenario puedes pegar el ID de tu canción y escucharla entera.",
	"Con tu avatar como línea, ¡eres tú quien corre el nivel!",
	"Si un tramo se te resiste, usa Continuar desde el último checkpoint.",
	"¿Viste los patos del lago? Dicen que nunca fallan un golpe.",
}

-- Nombres de los noobs (cuando no hay amigos que mostrar).
local NOOB_NAMES = { "Nubi", "Bloki", "Pixel", "Tito" }

local ANIMS = {
	R15 = { walk = "rbxassetid://507777826", idle = "rbxassetid://507766666", wave = "rbxassetid://507770239",
		sit = "rbxassetid://2506281703", dance = "rbxassetid://507771019" },
	R6 = { walk = "rbxassetid://180426354", idle = "rbxassetid://180435571", wave = "rbxassetid://128777973",
		sit = "rbxassetid://178130996", dance = "rbxassetid://182435998" },
}

LobbyNPCs.WALK_SPEED = 6.5
-- Cuantos pasean a la vez (06/10/2026: eran 4 y "se sentia vacio").
LobbyNPCs.MAX = 9

----------------------------------------------------------------------
-- El camino (puro, se prueba sin Roblox)
----------------------------------------------------------------------

-- El camino mas corto (en tramos) de un punto del grafo a otro.
function LobbyNPCs.route(graph, from, to)
	local adj = {}
	for _, e in ipairs(graph.edges) do
		adj[e[1]] = adj[e[1]] or {}
		adj[e[2]] = adj[e[2]] or {}
		table.insert(adj[e[1]], e[2])
		table.insert(adj[e[2]], e[1])
	end
	local prev, queue, head = { [from] = from }, { from }, 1
	while queue[head] do
		local n = queue[head]
		head += 1
		if n == to then
			break
		end
		for _, m in ipairs(adj[n] or {}) do
			if not prev[m] then
				prev[m] = n
				table.insert(queue, m)
			end
		end
	end
	if not prev[to] then
		return nil
	end
	local path = { to }
	while path[1] ~= from do
		table.insert(path, 1, prev[path[1]])
	end
	return path
end

-- Los sitios donde vale la pena pararse.
function LobbyNPCs.stops(graph)
	local list = {}
	for name, node in pairs(graph.nodes) do
		if node.stop then
			table.insert(list, name)
		end
	end
	table.sort(list)
	return list
end

-- Un consejo distinto al anterior.
function LobbyNPCs.tip(rng, last)
	local i
	repeat
		i = rng:NextInteger(1, #LobbyNPCs.TIPS)
	until i ~= last or #LobbyNPCs.TIPS < 2
	return LobbyNPCs.TIPS[i], i
end

----------------------------------------------------------------------
-- Los muñecos
----------------------------------------------------------------------

local function yawOf(dir)
	return math.atan2(-dir.X, -dir.Z)
end

-- Un amigo de verdad: su avatar, con la raiz anclada (el esqueleto cuelga
-- de ella y las animaciones lo mueven) y sus animaciones de andar,
-- quedarse quieto y saludar.
local function prepareAvatar(template, parent)
	local model = template:Clone()
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root then
		model:Destroy()
		return nil
	end
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.EvaluateStateMachine = false
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = d == root
			d.CanCollide = false
			d.CanTouch = false
			d.Massless = d ~= root
		end
	end
	-- La altura de la raiz, del propio avatar: no de su caja, que los
	-- accesorios estiran (ver Scenery.rootHeight).
	local _, size = model:GetBoundingBox()
	local hip = Scenery.rootHeight(humanoid, root)
	model.Parent = parent
	local rig = humanoid.RigType == Enum.HumanoidRigType.R6 and "R6" or "R15"
	local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)
	local tracks = {}
	pcall(function()
		for name, id in pairs(ANIMS[rig]) do
			local anim = Instance.new("Animation")
			anim.AnimationId = id
			tracks[name] = animator:LoadAnimation(anim)
		end
		tracks.walk.Looped = true
		tracks.idle.Looped = true
		tracks.wave.Looped = false
		tracks.wave.Priority = Enum.AnimationPriority.Action
		for _, key in ipairs({ "sit", "dance" }) do
			if tracks[key] then
				tracks[key].Looped = true
				tracks[key].Priority = Enum.AnimationPriority.Action
			end
		end
		tracks.idle:Play(0)
	end)
	return { model = model, root = root, head = model:FindFirstChild("Head") or root, hip = hip, height = size.Y, tracks = tracks }
end

-- Un noob de bloques, que mueve brazos y piernas a mano.
local function prepareNoob(parent)
	local model = Scenery.noob(parent)
	local rest = {}
	for _, p in ipairs(model:GetChildren()) do
		if p:IsA("BasePart") then
			rest[p] = p.CFrame
		end
	end
	return { model = model, noob = true, rest = rest, head = model:FindFirstChild("Head"), hip = 0, height = 5.2 }
end

-- El nombre encima de la cabeza (pequeño, solo de cerca).
local function nameTag(npc, name)
	local tag = Instance.new("BillboardGui")
	tag.Name = "NameTag"
	tag.Size = UDim2.fromOffset(112, 18)
	tag.StudsOffset = Vector3.new(0, 2, 0)
	tag.MaxDistance = 45
	tag.Parent = npc.head
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.45
	label.Text = name
	label.Parent = tag
end

-- El bocadillo con el consejo.
local function bubble(npc, text)
	local old = npc.head:FindFirstChild("TipBubble")
	if old then
		old:Destroy()
	end
	local gui = Instance.new("BillboardGui")
	gui.Name = "TipBubble"
	gui.Size = UDim2.fromOffset(300, 96)
	gui.StudsOffset = Vector3.new(0, 4.6, 0)
	gui.MaxDistance = 60
	gui.Parent = npc.head
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	frame.BackgroundTransparency = 0.04
	frame.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 18)
	corner.Parent = frame
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(242, 138, 178)
	stroke.Thickness = 3
	stroke.Parent = frame
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 12)
	pad.PaddingRight = UDim.new(0, 12)
	pad.PaddingTop = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.Parent = frame
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.TextWrapped = true
	label.TextColor3 = Color3.fromRGB(52, 48, 70)
	label.Text = text
	label.Parent = frame
	local size = Instance.new("UIScale")
	size.Scale = 0.6
	size.Parent = frame
	TweenService:Create(size, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	task.delay(6, function()
		if gui.Parent then
			gui:Destroy()
		end
	end)
end

----------------------------------------------------------------------
-- Pasear
----------------------------------------------------------------------

local function nodeAt(graph, name)
	local n = graph.nodes[name]
	return Lobby.at(n[1], n[2], 0)
end

--[[
	EL SUELO DE VERDAD bajo un NPC: la plaza, las parcelas, las calles, los
	senderos y la playa no estan a la misma altura que el cesped. Un rayo
	hacia abajo contra el lobby (solo responde lo que se pisa: el decorado
	no participa en los rayos) da la altura justa. Fuera de Roblox (las
	pruebas) no hay rayos: nil.
]]
local rayParams = nil
local function floorAt(pos)
	local ok, y = pcall(function()
		local lobby = workspace:FindFirstChild("Lobby")
		if not lobby then
			return nil
		end
		if not rayParams then
			rayParams = RaycastParams.new()
			rayParams.FilterType = Enum.RaycastFilterType.Include
		end
		rayParams.FilterDescendantsInstances = { lobby }
		local hit = workspace:Raycast(pos + Vector3.new(0, 4, 0), Vector3.new(0, -12, 0), rayParams)
		return hit and hit.Position.Y or nil
	end)
	return ok and y or nil
end

--[[
	LAS ACTIVIDADES de las paradas (06/10/2026): en una parada con `act`
	(ver Lobby.WALKERS) el amigo no solo mira: se SIENTA en la banca (la
	fuente, el picnic, el molino), PESCA en la orilla del lago (caña en la
	mano, hilo y corcho que se mece) o BAILA en el escenario. Un rato, y
	sigue paseando. Los noobs de bloques solo miran.
]]
local function makeRod(npc)
	local model = npc.body.model
	local hand = model:FindFirstChild("RightHand") or model:FindFirstChild("Right Arm")
	if not hand then
		return nil
	end
	local rod = Instance.new("Model")
	rod.Name = "Rod"
	local function rodPart(size, offset, color)
		local p = Instance.new("Part")
		p.Size = size
		p.Color = color
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.CastShadow = false
		p.CFrame = hand.CFrame * offset
		p.Parent = rod
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = hand
		weld.Part1 = p
		weld.Parent = p
		return p
	end
	local grip = CFrame.new(0, -hand.Size.Y / 2, 0) * CFrame.Angles(math.rad(-55), 0, 0)
	rodPart(Vector3.new(0.3, 1.2, 0.3), grip, Color3.fromRGB(70, 60, 90))
	local stick = rodPart(Vector3.new(0.14, 5.5, 0.14), grip * CFrame.new(0, 3.3, 0), Color3.fromRGB(160, 212, 255))
	local tip = Instance.new("Attachment")
	tip.Position = Vector3.new(0, 2.75, 0)
	tip.Parent = stick
	rod.Parent = model
	local bobber = Instance.new("Part")
	bobber.Shape = Enum.PartType.Ball
	bobber.Size = Vector3.new(0.6, 0.6, 0.6)
	bobber.Color = Color3.fromRGB(255, 96, 110)
	bobber.Anchored = true
	bobber.CanCollide = false
	bobber.CanQuery = false
	bobber.CanTouch = false
	bobber.Parent = rod
	local a = Instance.new("Attachment")
	a.Parent = bobber
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = tip, a
	beam.Width0, beam.Width1 = 0.05, 0.05
	beam.Color = ColorSequence.new(Color3.new(1, 1, 1))
	beam.FaceCamera = true
	beam.CurveSize0 = -1
	beam.Parent = bobber
	return { model = rod, bobber = bobber }
end

local function startAct(npc, act, name, now)
	npc.state = "act"
	npc.act = act
	npc.actUntil = now + npc.rng:NextNumber(12, 22)
	npc.seated = false
	local tracks = npc.body.tracks
	if act == "sit" then
		local cf = Lobby.benchFor(name)
		npc.actSpot = cf.Position
		npc.seatYaw = yawOf(cf.LookVector)
	elseif act == "fish" then
		local lake = Lobby.lakeCenter()
		local toward = ((lake - npc.pos) * Vector3.new(1, 0, 1)).Unit
		npc.targetYaw = yawOf(toward)
		npc.rod = makeRod(npc)
		npc.bobberAt = npc.pos + toward * 11
	elseif act == "dance" then
		if tracks.idle then
			tracks.idle:Stop(0.3)
		end
		if tracks.dance then
			tracks.dance:Play(0.3)
		end
	end
end

local function endAct(npc)
	local tracks = npc.body.tracks
	for _, key in ipairs({ "sit", "dance" }) do
		if tracks[key] and tracks[key].IsPlaying then
			tracks[key]:Stop(0.3)
		end
	end
	if tracks.idle and not tracks.idle.IsPlaying then
		tracks.idle:Play(0.3)
	end
	if npc.rod then
		npc.rod.model:Destroy()
		npc.rod = nil
	end
	npc.act, npc.seated, npc.actSpot = nil, false, nil
end

--[[
	Cada frame. Estados:
	  idle  parado (en un sitio que mira, o un momento en un cruce);
	  walk  andando por su camino, tramo a tramo, girando con suavidad;
	  talk  hablando contigo: te mira hasta que acaba el consejo;
	  exiting   saliendo por la puerta de la roca hasta el paseo;
	  entering  entrando por la puerta (al llegar, "gone": se va).
]]
local function stepNPC(self, npc, dt, now)
	local graph = Lobby.WALKERS
	if npc.state == "gone" then
		return
	end
	if npc.state == "act" then
		if now > npc.actUntil then
			endAct(npc)
			npc.state = "idle"
			npc.idleUntil = now + npc.rng:NextNumber(1, 2.5)
		elseif npc.act == "sit" and not npc.seated then
			-- Hasta la banca, y a sentarse.
			local to = (npc.actSpot - npc.pos) * Vector3.new(1, 0, 1)
			local step = npc.speed * 0.7 * dt
			if to.Magnitude <= step + 0.05 then
				npc.pos = Vector3.new(npc.actSpot.X, npc.pos.Y, npc.actSpot.Z)
				npc.seated = true
				npc.targetYaw = npc.seatYaw
				local tracks = npc.body.tracks
				if tracks.idle then
					tracks.idle:Stop(0.2)
				end
				if tracks.sit then
					tracks.sit:Play(0.3)
				end
			else
				npc.pos += to.Unit * step
				npc.targetYaw = yawOf(to.Unit)
			end
		elseif npc.act == "fish" and npc.rod then
			npc.rod.bobber.CFrame = CFrame.new(Vector3.new(npc.bobberAt.X, Lobby.GRASS_TOP - 0.35 + math.sin(now * 2.4) * 0.12, npc.bobberAt.Z))
		end
	elseif npc.state == "talk" then
		local character = Players.LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root then
			local dir = (root.Position - npc.pos) * Vector3.new(1, 0, 1)
			if dir.Magnitude > 0.1 then
				npc.targetYaw = yawOf(dir.Unit)
			end
		end
		if now > npc.talkUntil then
			npc.state = npc.path and #npc.path > 0 and "walk" or "idle"
			npc.idleUntil = now + npc.rng:NextNumber(1, 3)
		end
	elseif npc.state == "idle" then
		if npc.resume and now > npc.idleUntil then
			-- Se paro un momento en un cruce: sigue su camino.
			npc.resume = nil
			npc.state = "walk"
		elseif now > npc.idleUntil then
			-- A otro sitio, que no sea donde ya esta otro.
			local stops = LobbyNPCs.stops(graph)
			local taken = {}
			for _, other in ipairs(self.npcs) do
				if other ~= npc and other.goal then
					taken[other.goal] = true
				end
			end
			local goal
			if npc.visits and npc.visits <= 0 then
				-- Ya vio bastante: vuelve a la puerta de la roca.
				goal = "puerta"
				npc.leaving = true
			else
				for _ = 1, 8 do
					goal = stops[npc.rng:NextInteger(1, #stops)]
					if goal ~= npc.at and not taken[goal] then
						break
					end
				end
			end
			local path = LobbyNPCs.route(graph, npc.at, goal)
			if path and #path > 1 then
				table.remove(path, 1)
				npc.path = path
				npc.goal = goal
				npc.state = "walk"
			else
				npc.idleUntil = now + 2
			end
		elseif now > (npc.lookAt or 0) then
			-- Parado, de vez en cuando mira hacia otro lado.
			npc.lookAt = now + npc.rng:NextNumber(2.5, 5)
			npc.targetYaw = npc.yaw + npc.rng:NextNumber(-1.2, 1.2)
		end
	elseif npc.state == "walk" then
		local name = npc.path[1]
		local target = nodeAt(graph, name)
		local last = #npc.path == 1
		-- Cada uno va un poco a su lado del camino, y donde se para, a un
		-- sitio algo distinto: asi no van en fila india ni se amontonan.
		-- El lado se mide sobre el TRAMO (del punto de antes al de ahora), que
		-- es fijo: medido desde donde esta, giraria alrededor del punto.
		local seg = target - nodeAt(graph, npc.at)
		local flat = Vector3.new(seg.X, 0, seg.Z)
		local side = flat.Magnitude > 0.01 and Vector3.new(-flat.Z, 0, flat.X).Unit or Vector3.zero
		local aim = target + side * npc.lane + (last and npc.jitter or Vector3.zero)
		local to = aim - npc.pos
		to = Vector3.new(to.X, 0, to.Z)
		local step = npc.speed * dt
		if to.Magnitude <= step + 0.05 then
			npc.pos = Vector3.new(aim.X, 0, aim.Z) + Vector3.new(0, Lobby.ORIGIN.Y, 0)
			npc.at = name
			table.remove(npc.path, 1)
			if #npc.path == 0 and npc.leaving and name == "puerta" then
				npc.state = "entering"
			elseif #npc.path == 0 then
				npc.state = "idle"
				npc.goal = nil
				npc.idleUntil = now + npc.rng:NextNumber(5, 11)
				if npc.visits and graph.nodes[name].stop then
					npc.visits -= 1
				end
				-- En una parada con algo que hacer, lo hace (no los noobs).
				local act = graph.nodes[name].act
				if act and not npc.body.noob and npc.body.tracks and npc.body.tracks.idle then
					startAct(npc, act, name, now)
				end
			elseif not graph.nodes[name].stop and npc.rng:NextNumber() < 0.12 then
				-- A veces se para un momento en un cruce, a mirar.
				npc.state = "idle"
				npc.idleUntil = now + npc.rng:NextNumber(1, 2.5)
				npc.resume = true
			end
		else
			npc.pos += to.Unit * step
			npc.targetYaw = yawOf(to.Unit)
		end
	elseif npc.state == "exiting" or npc.state == "entering" then
		-- Entre la puerta y el paseo, en linea recta y algo mas despacio.
		local point = npc.state == "exiting" and nodeAt(graph, "puerta") or Lobby.doorway()
		local to = (point - npc.pos) * Vector3.new(1, 0, 1)
		local step = npc.speed * 0.8 * dt
		if npc.state == "entering" and self.openDoor and to.Magnitude < 7 then
			self.openDoor(now)
		end
		if to.Magnitude <= step + 0.05 then
			npc.pos = Vector3.new(point.X, Lobby.ORIGIN.Y, point.Z)
			if npc.state == "exiting" then
				npc.at = "puerta"
				npc.state = "idle"
				npc.idleUntil = now + npc.rng:NextNumber(0.5, 1.5)
			else
				npc.state = "gone"
				return
			end
		else
			npc.pos += to.Unit * step
			npc.targetYaw = yawOf(to.Unit)
		end
	end

	-- Girar con suavidad hacia donde mira.
	local diff = (npc.targetYaw - npc.yaw + math.pi) % (math.pi * 2) - math.pi
	npc.yaw += diff * math.min(dt * 7, 1)

	-- Animacion: andar o estar quieto.
	local walking = npc.state == "walk" or npc.state == "exiting" or npc.state == "entering"
	local body = npc.body
	if body.tracks and body.tracks.walk then
		if walking and not npc.walking then
			body.tracks.idle:Stop(0.2)
			body.tracks.walk:Play(0.2)
			body.tracks.walk:AdjustSpeed(npc.speed / 8)
		elseif not walking and npc.walking then
			body.tracks.walk:Stop(0.25)
			body.tracks.idle:Play(0.25)
		end
	end
	npc.walking = walking

	-- A ras del suelo de verdad, suave al subir un bordillo o un escalon.
	local floor = floorAt(npc.pos)
	if floor then
		npc.floorY = npc.floorY and npc.floorY + (floor - npc.floorY) * math.min(dt * 12, 1) or floor
	end
	local ground = npc.floorY or npc.pos.Y
	-- Sentado: la cadera a la altura del asiento (la banca mide 1.4).
	if npc.seated then
		ground = Lobby.GRASS_TOP + 1.4 - npc.body.hip + 1.5
	end
	local base = CFrame.new(npc.pos.X, ground, npc.pos.Z) * CFrame.Angles(0, npc.yaw, 0)
	if body.noob then
		body.model:PivotTo(base)
		local swing = walking and math.sin(now * 8 + npc.phase) * 0.6 or 0
		local origin = base
		for part, rest in pairs(body.rest) do
			local rel = rest
			local a = 0
			if part.Name == "LeftLeg" or part.Name == "RightArm" then
				a = swing
			elseif part.Name == "RightLeg" or part.Name == "LeftArm" then
				a = -swing
			end
			if npc.waving and part.Name == "RightArm" then
				a = math.rad(160) + math.sin(now * 10) * 0.3
			end
			local pivotY = part.Name:find("Leg") and 2 or 4
			part.CFrame = origin * CFrame.new(rel.Position.X, pivotY, 0) * CFrame.Angles(a, 0, 0)
				* CFrame.new(0, rel.Position.Y - pivotY, rel.Position.Z) * rel.Rotation
		end
	else
		body.root.CFrame = base + Vector3.new(0, body.hip, 0)
	end
end

-- Para las pruebas: un paso de un NPC y un noob para pasear.
LobbyNPCs.step = stepNPC
LobbyNPCs.noob = prepareNoob

local function talk(npc)
	-- Si estaba sentado, pescando o bailando, lo deja para hablarte.
	if npc.state == "act" then
		endAct(npc)
	end
	npc.state = "talk"
	npc.talkUntil = os.clock() + 6
	local text, index = LobbyNPCs.tip(npc.rng, npc.lastTip)
	npc.lastTip = index
	bubble(npc.body, text)
	local tracks = npc.body.tracks
	if tracks and tracks.wave then
		tracks.wave:Play(0.1)
	elseif npc.body.noob then
		npc.waving = true
		task.delay(1.6, function()
			npc.waving = false
		end)
	end
end

--[[
	A quien le toca salir: el siguiente de la lista que no este paseando ya,
	dando la vuelta (los que aun no se han visto van primero, porque la
	lista se recorre en orden y empieza por el principio).
]]
function LobbyNPCs.nextEntry(pool, cursor, visible)
	for k = 1, #pool do
		local i = (cursor + k - 1) % #pool + 1
		if not visible[pool[i].name] then
			return pool[i], i
		end
	end
	return nil, cursor
end

-- Cuantos pasean a la vez: siempre uno menos que los que hay (para que
-- vayan variando), hasta el maximo.
function LobbyNPCs.target(poolSize)
	if poolSize <= 2 then
		return math.min(poolSize, 1)
	end
	return math.min(LobbyNPCs.MAX, poolSize - 1)
end

function LobbyNPCs.start()
	local self = { npcs = {}, running = true, pool = {}, visible = {}, cursor = 0, nextSpawnAt = math.huge }
	local folder = Instance.new("Folder")
	folder.Name = "LobbyNPCs"
	folder.Parent = workspace
	self.folder = folder
	local graph = Lobby.WALKERS
	local stops = LobbyNPCs.stops(graph)

	-- La puerta de la roca: se abre girando sobre su bisagra.
	local door = nil
	task.spawn(function()
		local lobby = workspace:WaitForChild("Lobby", 30)
		local model = lobby and lobby:FindFirstChild("FriendDoor", true)
		local hinge = model and model:FindFirstChild("Hinge")
		if not hinge then
			return
		end
		local pieces = {}
		for _, p in ipairs(model:GetChildren()) do
			if p:IsA("BasePart") and p ~= hinge then
				table.insert(pieces, { part = p, rel = hinge.CFrame:ToObjectSpace(p.CFrame) })
			end
		end
		door = { hinge = hinge.CFrame, pieces = pieces, angle = 0, openUntil = 0 }
	end)
	function self.openDoor(now)
		if door then
			door.openUntil = math.max(door.openUntil, now + 1.6)
		end
	end

	-- Uno nuevo: desde la puerta (sale de la roca) o ya en un sitio.
	local function spawn(entry, fromDoor, now)
		local body = entry.template and prepareAvatar(entry.template, folder) or prepareNoob(folder)
		local rng = Random.new(math.floor(now * 1000) % 100000 + #self.npcs * 7919)
		local start = fromDoor and "puerta" or stops[rng:NextInteger(1, #stops)]
		local npc = {
			body = body, rng = rng, at = start, name = entry.name,
			state = fromDoor and "exiting" or "idle",
			pos = fromDoor and Lobby.doorway() or (nodeAt(graph, start) + Vector3.new(rng:NextNumber(-2, 2), 0, rng:NextNumber(-2, 2))),
			yaw = rng:NextNumber(0, math.pi * 2), idleUntil = now + rng:NextNumber(0, 5),
			speed = LobbyNPCs.WALK_SPEED * rng:NextNumber(0.85, 1.12),
			lane = rng:NextNumber(-1.3, 1.3),
			jitter = Vector3.new(rng:NextNumber(-2.5, 2.5), 0, rng:NextNumber(-2.5, 2.5)),
			phase = rng:NextNumber(0, 6),
			-- Cuantos sitios visita antes de volver a casa.
			visits = rng:NextInteger(2, 4),
		}
		if fromDoor then
			local out = nodeAt(graph, "puerta") - npc.pos
			npc.yaw = yawOf(Vector3.new(out.X, 0, out.Z).Unit)
			self.openDoor(now)
		end
		npc.targetYaw = npc.yaw
		nameTag(body, entry.name)
		-- Hablar: el aviso de Roblox al acercarse (tecla E, toque o mando).
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Hablar"
		prompt.ObjectText = entry.name
		prompt.HoldDuration = 0
		prompt.MaxActivationDistance = 10
		prompt.RequiresLineOfSight = false
		prompt.Parent = body.root or body.head
		prompt.Triggered:Connect(function()
			if npc.state ~= "exiting" and npc.state ~= "entering" and npc.state ~= "gone" then
				talk(npc)
			end
		end)
		self.visible[entry.name] = true
		table.insert(self.npcs, npc)
	end

	task.spawn(function()
		-- Los avatares de tus amigos (LobbyService los va dejando en tu
		-- PlayerGui, uno a uno); sin ellos, noobs.
		local gui = Players.LocalPlayer:WaitForChild("PlayerGui", 20)
		local source = gui and gui:WaitForChild("FriendAvatars", 25)
		local function add(m)
			if m:IsA("Model") then
				table.insert(self.pool, { template = m:Clone(), name = m:GetAttribute("FriendName") or m.Name })
			end
		end
		if source then
			for _, m in ipairs(source:GetChildren()) do
				add(m)
			end
			source.ChildAdded:Connect(function(m)
				task.wait()
				add(m)
			end)
			for _ = 1, 150 do
				if source:GetAttribute("Ready") or #self.pool >= 2 then
					break
				end
				task.wait(0.2)
			end
		end
		if not self.running then
			return
		end
		if #self.pool == 0 then
			for _, name in ipairs(NOOB_NAMES) do
				table.insert(self.pool, { name = name })
			end
		end
		-- Al entrar ya hay un par paseando; los demas van saliendo.
		local now = os.clock()
		for _ = 1, math.min(2, LobbyNPCs.target(#self.pool)) do
			local entry, index = LobbyNPCs.nextEntry(self.pool, self.cursor, self.visible)
			if entry then
				self.cursor = index
				spawn(entry, false, now)
			end
		end
		self.nextSpawnAt = now + 4
	end)

	local last = os.clock()
	self.connection = RunService.Heartbeat:Connect(function()
		local now = os.clock()
		local dt = math.min(now - last, 0.1)
		last = now
		if self.paused then
			return
		end
		for i = #self.npcs, 1, -1 do
			local npc = self.npcs[i]
			stepNPC(self, npc, dt, now)
			if npc.state == "gone" then
				-- Entro en la roca: se va, y al rato sale otro.
				npc.body.model:Destroy()
				self.visible[npc.name] = nil
				table.remove(self.npcs, i)
				self.nextSpawnAt = math.max(self.nextSpawnAt, now + npc.rng:NextNumber(4, 9))
			end
		end
		if #self.pool > 0 and #self.npcs < LobbyNPCs.target(#self.pool) and now >= self.nextSpawnAt then
			local entry, index = LobbyNPCs.nextEntry(self.pool, self.cursor, self.visible)
			if entry then
				self.cursor = index
				spawn(entry, true, now)
			end
			self.nextSpawnAt = now + math.random(6, 14)
		end
		-- La puerta: se abre (hacia fuera) mientras alguien pasa, y se cierra.
		if door then
			local goal = now < door.openUntil and math.rad(-105) or 0
			door.angle += (goal - door.angle) * math.min(dt * 5, 1)
			local cf = door.hinge * CFrame.Angles(0, door.angle, 0)
			for _, piece in ipairs(door.pieces) do
				piece.part.CFrame = cf * piece.rel
			end
		end
	end)

	-- Mientras se juega un nivel los amigos no estan (ni sus nombres): se
	-- quitan del mundo y se quedan quietos; al volver a la plaza, vuelven.
	function self.setActive(on)
		self.paused = not on
		folder.Parent = on and workspace or nil
	end

	function self.stop()
		self.running = false
		if self.connection then
			self.connection:Disconnect()
		end
		folder:Destroy()
	end
	return self
end

return LobbyNPCs
