--[[
	LAS PUERTAS DE LAS ZONAS (09/10/2026), del lado del cliente: el seto
	del parque tiene una puerta grande en cada zona tematica (las arma
	Lobby, cerradas). Aqui se abren cuando te acercas (a menos de OPEN_AT
	studs) y se cierran cuando te vas. Cada jugador las ve abrirse para el
	(y pasa por ellas: el choque de tu personaje lo calcula tu maquina).

	(21/11/2026, el dueño: "mira cómo es la animación cuando te acercas y se
	abre la puerta y la arreglas"; "el marco redondo con la puerta cuadrada
	buguea la animación y se traspasa") Antes las hojas giraban 100 grados
	hacia la zona y atravesaban el ARCO REDONDO de la cúpula de cristal
	(LobbyLife.Dome: tiene su arco justo detrás de cada puerta, por fuera),
	se metían en las torres y chocaban mientras se movían (empujaban). Ahora
	se abren HACIA EL PARQUE (ahí no hay nada), 88 grados sobre una
	bisagra un poco dentro del hueco (no tocan la torre), con un pequeño
	rebote al final, y mientras no están cerradas del todo no chocan.

	(21/11/2026) LAS PUERTAS DE LOS MUROS ENTRE ZONAS (Lobby.ZONE_WALL): se
	abren igual, pero SOLO para el dueño (Config.editors); para los demás
	siguen cerradas (las zonas se irán abriendo con las canciones).

	(21/11/2026, tarde) Y LAS DEL SETO TAMBIÉN: cada puerta se abre solo a
	quien tenga abierta su zona (atributo "ZonasAbiertas" que pone el
	servidor, ver Lobby.zonasAbiertas); la de un muro, a quien tenga las dos
	zonas que separa. Hoy, solo el dueño.
]]

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))
local Config = require(Modules:WaitForChild("Config"))

local LobbyGates = {}

LobbyGates.OPEN_AT = 30
LobbyGates.OPEN_ANGLE = math.rad(88)
LobbyGates.WALL_OPEN_AT = 22
LobbyGates.WALL_OPEN_ANGLE = math.rad(88)
LobbyGates.HINGE_IN = 0.45 -- la bisagra, hacia dentro del hueco (no roza la torre)

-- Cuanto se abre (0..1) con suavidad: sale rapido, frena y se pasa un
-- poquito antes de quedarse (un rebote suave, de puerta pesada).
function LobbyGates.ease(t)
	t = math.clamp(t, 0, 1)
	local c = 1.1
	local u = t - 1
	return 1 + (c + 1) * u ^ 3 + c * u ^ 2
end

-- ¿Puede este jugador abrir las puertas de los muros entre zonas? (el
-- dueño siempre; los demás, según sus zonas abiertas)
function LobbyGates.canOpenWalls(userId)
	return Config.editors[userId] == true
end

function LobbyGates.start()
	local self = { gates = {}, walls = {} }
	local player = Players.LocalPlayer
	-- las zonas abiertas de este jugador (las pone el servidor)
	local zonas = {}
	local function leerZonas()
		-- (el dueño ya recibe "*" del servidor: aquí manda solo el atributo)
		zonas = Lobby.zonasAbiertas(player)
		for id, g in pairs(self.gates) do
			g.all = Lobby.puedeEntrarZona(zonas, id)
		end
		for i, g in pairs(self.walls) do
			local b, n = Lobby.BIOMES[i], Lobby.BIOMES[i % #Lobby.BIOMES + 1]
			g.all = Lobby.puedeEntrarZona(zonas, b.id) and Lobby.puedeEntrarZona(zonas, n.id)
		end
	end
	local owner = false -- (lo de cada puerta va en g.all)
	for _, b in ipairs(Lobby.BIOMES) do
		-- (dir -1: hacia +z, el parque; fixed: no cambia según de dónde vengas)
		self.gates[b.id] = { frame = Lobby.gateFrame(b.id), open = 0, half = Lobby.GATE_HALF, dir = -1, fixed = true, all = false }
	end
	for i in ipairs(Lobby.BIOMES) do
		self.walls[i] = { frame = Lobby.zoneWallFrame(i), open = 0, half = Lobby.ZONE_WALL.half, dir = 1, all = false }
	end
	leerZonas()
	player:GetAttributeChangedSignal("ZonasAbiertas"):Connect(leerZonas)
	-- las hojas de una puerta, con su bisagra (de los datos, no de las
	-- piezas: con streaming podrian llegar tarde)
	local function doorsOf(g, name)
		g.doors = {}
		g.placed = false
		for _, d in ipairs(g.model:GetChildren()) do
			if d:IsA("Model") and d.Name == name then
				local s = d:GetAttribute("Side") or 1
				local solid = {}
				for _, p in ipairs(d:GetDescendants()) do
					if p:IsA("BasePart") and p.CanCollide then
						table.insert(solid, p)
					end
				end
				table.insert(g.doors, {
					model = d,
					side = s,
					hinge = g.frame * CFrame.new(s * (g.half - LobbyGates.HINGE_IN), 0, 0),
					-- de la bisagra al pivote del modelo (en el borde de la hoja)
					back = CFrame.new(s * LobbyGates.HINGE_IN, 0, 0),
					solid = solid,
				})
			end
		end
	end
	local function findModels()
		local lobby = workspace:FindFirstChild("Lobby")
		local fence = lobby and lobby:FindFirstChild("ParkFence", true)
		if fence then
			for id, g in pairs(self.gates) do
				if not (g.model and g.model.Parent) then
					g.model = fence:FindFirstChild("Gate_" .. id)
					g.doors = nil
				end
				if g.model and not g.doors then
					doorsOf(g, "GateDoor")
				end
			end
		end
		local walls = lobby and lobby:FindFirstChild("ZoneWalls", true)
		if walls then
			for i, g in pairs(self.walls) do
				if not (g.model and g.model.Parent) then
					local b, n = Lobby.BIOMES[i], Lobby.BIOMES[i % #Lobby.BIOMES + 1]
					local wm = walls:FindFirstChild("ZoneWall_" .. b.id .. "_" .. n.id)
					g.model = wm and wm:FindFirstChild("ZoneGate")
					g.doors = nil
				end
				if g.model and not g.doors then
					doorsOf(g, "ZoneDoor")
				end
			end
		end
	end
	-- mueve las hojas: `dir` 1 abre hacia -z, -1 hacia +z
	local function place(g, maxAngle)
		local angle = maxAngle * LobbyGates.ease(g.open)
		local cerrada = g.open <= 0
		for _, d in ipairs(g.doors) do
			if d.model.Parent then
				d.model:PivotTo(d.hinge * CFrame.Angles(0, -d.side * angle * g.dir, 0) * d.back)
			end
			-- moviéndose o abierta no choca (no empuja a nadie); cerrada, sí
			if d.cerrada ~= cerrada then
				d.cerrada = cerrada
				for _, p in ipairs(d.solid) do
					p.CanCollide = cerrada
				end
			end
		end
	end
	local lastFind = 0
	self.connection = RunService.Heartbeat:Connect(function(dt)
		if self.paused then
			return
		end
		local now = os.clock()
		if now - lastFind > 1 then
			lastFind = now
			findModels()
		end
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local function step(g, openAt, maxAngle)
			local near = false
			if root and (g.all or owner) then
				local d = (root.Position - g.frame.Position) * Vector3.new(1, 0, 1)
				near = d.Magnitude < openAt
				-- al empezar a abrirse, hacia el otro lado del que vienes
				if near and g.open == 0 and not g.fixed then
					g.dir = d:Dot(g.frame.ZVector) >= 0 and 1 or -1
				end
			end
			local before = g.open
			g.open = math.clamp(g.open + (near and dt / 1.1 or -dt / 1.4), 0, 1)
			if g.doors and (g.open ~= before or not g.placed) then
				g.placed = true
				place(g, maxAngle)
			end
		end
		for _, g in pairs(self.gates) do
			step(g, LobbyGates.OPEN_AT, LobbyGates.OPEN_ANGLE)
		end
		for _, g in pairs(self.walls) do
			step(g, LobbyGates.WALL_OPEN_AT, LobbyGates.WALL_OPEN_ANGLE)
		end
	end)
	function self.setActive(on)
		self.paused = not on
	end
	return self
end

return LobbyGates
