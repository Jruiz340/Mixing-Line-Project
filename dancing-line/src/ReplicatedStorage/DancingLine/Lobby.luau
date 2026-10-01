--[[
	Lobby
	El hub donde los jugadores se encuentran con su avatar antes de jugar.
	La distribucion sigue la referencia del lobby isometrico: una PLAZA
	redonda en el centro con el tablero de records, y alrededor ESTACIONES
	en plataformas separadas unidas por pasarelas blancas; por cada pasarela
	corre una LINEA de color en zigzag desde la estacion hasta el centro (la
	linea del juego es lo que une el hub). En las esquinas asoman los BIOMAS
	de cada mundo, y entre todo flotan formas geometricas de colores.

	Estaciones:
	  - un portal por mundo (un mundo = un tema), en las diagonales, con el
	    bioma de ese mundo detras;
	  - Musica (este): cabina de DJ y un piano, como el nivel del piano;
	  - Comunidad (oeste): la mesa de dibujo del editor; acercarse abre la
	    pestana de la comunidad.

	Como todo lo demas, es datos: los mundos salen de Config.themes y el
	paisaje lo siembra Scenery con semilla fija; servidor y cliente arman lo
	mismo. El servidor arma la geometria (build), sobre la que caminan los
	personajes; cada cliente arma encima lo que se mueve (buildLife) y
	escribe los tableros. Lo animado nunca viaja por la red.

	Vive lejos del origen en horizontal (no en altura: la Atmosphere de
	Roblox se adelgaza al subir y el cielo se vuelve azul), para no cruzarse
	con los niveles, que cada cliente construye en el origen hacia +X +Z.
]]

local Config = require(script.Parent.Config)
local Scenery = require(script.Parent.Scenery)
local PathBuilder = require(script.Parent.PathBuilder)
local Chart = require(script.Parent.Chart)

local Lobby = {}

Lobby.ORIGIN = Vector3.new(-2600, 0, -2600)

-- Medidas del hub. Radio de la plaza, distancia del centro a cada tipo
-- de estacion, y a los biomas y montanas del fondo.
Lobby.PLAZA_RADIUS = 24
Lobby.WORLD_DISTANCE = 82
Lobby.STATION_DISTANCE = 68
Lobby.BIOME_DISTANCE = 128
Lobby.MOUNTAIN_DISTANCE = 250
Lobby.PLATFORM_RADIUS = 17
Lobby.WALK_WIDTH = 8

-- Un mundo es un tema con nombre visible.
Lobby.WORLDS = {
	{ id = "bosque", label = "Bosque" },
	{ id = "noche", label = "Noche" },
	{ id = "cueva", label = "Cueva" },
	{ id = "desierto", label = "Desierto" },
}

--[[
	Las estaciones alrededor de la plaza, por angulo (0 = +X, 90 = +Z). Los
	mundos en las diagonales, musica al este, comunidad al oeste; norte y
	sur quedan libres para respirar (al sur aparece quien entra).
]]
Lobby.STATIONS = {
	{ id = "bosque", kind = "world", angle = 45 },
	{ id = "noche", kind = "world", angle = 135 },
	{ id = "cueva", kind = "world", angle = 225 },
	{ id = "desierto", kind = "world", angle = 315 },
	{ id = "musica", kind = "music", angle = 0, label = "Música", color = Color3.fromRGB(255, 150, 80) },
	{ id = "comunidad", kind = "community", angle = 180, label = "Comunidad", color = Color3.fromRGB(70, 205, 190) },
}

-- Cielo menta arriba y durazno en el horizonte, como la referencia;
-- plataformas blancas con los lados menta.
Lobby.theme = {
	ground = Color3.fromRGB(150, 216, 202),
	fog = Color3.fromRGB(214, 240, 232),
	skyDecay = Color3.fromRGB(255, 224, 206),
	ambient = Color3.fromRGB(184, 190, 184),
	path = Color3.fromRGB(242, 244, 248),
	pathAlt = Color3.fromRGB(222, 228, 236),
	route = Color3.fromRGB(232, 236, 242),
	edge = Color3.fromRGB(122, 196, 184),
	trail = Color3.fromRGB(255, 110, 146),
	corner = Color3.fromRGB(255, 208, 96),
	props = "bosque",
}

-- El lobby de noche (modo oscuro): cielo violeta oscuro, luz baja y fria;
-- lo de neon (lineas, gemas, umbrales) brilla mas. La geometria es la
-- misma: solo cambia la luz, en el cliente de quien lo eligio.
Lobby.nightTheme = table.clone(Lobby.theme)
Lobby.nightTheme.fog = Color3.fromRGB(24, 22, 46)
Lobby.nightTheme.skyDecay = Color3.fromRGB(62, 40, 90)
Lobby.nightTheme.ambient = Color3.fromRGB(92, 98, 138)
Lobby.nightTheme.brightness = 0.9

function Lobby.themeFor(dark)
	return dark and Lobby.nightTheme or Lobby.theme
end

-- Los letreros: placa oscura con borde cian y texto blanco.
local SIGN_BG = Color3.fromRGB(34, 58, 72)
local SIGN_STROKE = Color3.fromRGB(110, 232, 255)

-- Formas que flotan: pasteles saturados.
local FLOATER_COLORS = {
	Color3.fromRGB(70, 205, 190),
	Color3.fromRGB(255, 120, 150),
	Color3.fromRGB(255, 150, 80),
	Color3.fromRGB(255, 210, 90),
	Color3.fromRGB(160, 120, 240),
	Color3.fromRGB(90, 160, 255),
}

local function dirOf(angle)
	local a = math.rad(angle)
	return Vector3.new(math.cos(a), 0, math.sin(a))
end

-- Centro de una estacion en el suelo y la direccion hacia la plaza.
function Lobby.stationFrame(station)
	local dir = dirOf(station.angle)
	local distance = station.kind == "world" and Lobby.WORLD_DISTANCE or Lobby.STATION_DISTANCE
	local at = Lobby.ORIGIN + dir * distance
	return at, -dir
end

local function stationById(id)
	for _, station in ipairs(Lobby.STATIONS) do
		if station.id == id then
			return station
		end
	end
	return nil
end

-- Donde reaparece quien vuelve de un mundo: delante de su portal, mirando
-- a la plaza, fuera del alcance del disparador. Sin mundo, al sur de la
-- plaza mirando al tablero.
function Lobby.spawnFrame(worldId)
	local station = worldId and stationById(worldId)
	if station then
		local at, inward = Lobby.stationFrame(station)
		local pos = at + inward * 10 + Vector3.new(0, 3.5, 0)
		return CFrame.lookAt(pos, pos + inward)
	end
	local pos = Lobby.ORIGIN + Vector3.new(0, 3.5, Lobby.PLAZA_RADIUS - 5)
	return CFrame.lookAt(pos, Lobby.ORIGIN + Vector3.new(0, 3.5, 0))
end

--[[
	Disparadores: el punto que hay que cruzar en cada estacion y que hace.
	{ id, kind, center, reach }. En un portal es el umbral; en comunidad,
	el frente de la mesa de dibujo.
]]
Lobby.GATE_REACH = 4.6

function Lobby.triggers()
	local list = {}
	for _, station in ipairs(Lobby.STATIONS) do
		local at, inward = Lobby.stationFrame(station)
		if station.kind == "world" then
			table.insert(list, { id = station.id, kind = "world", center = at + Vector3.new(0, 5, 0), reach = Lobby.GATE_REACH })
		elseif station.kind == "community" then
			table.insert(list, { id = station.id, kind = "community", center = at + inward * 5 + Vector3.new(0, 3, 0), reach = 4.2 })
		elseif station.kind == "music" then
			-- Delante del piano: acercarse abre la previsualizacion de canciones.
			table.insert(list, { id = station.id, kind = "music", center = at + inward * 10 + Vector3.new(0, 3, 0), reach = 6.5 })
		end
	end
	return list
end

-- Cuantos niveles del juego transcurren en un mundo.
function Lobby.levelCount(worldId)
	local count = 0
	for _, id in ipairs(Chart.listLevels()) do
		local level = Chart.getLevel(id)
		if (level.theme or Config.defaultTheme) == worldId then
			count += 1
		end
	end
	-- Los oficiales del editor tambien son del juego.
	for _, id in ipairs(Chart.listRegistered()) do
		local level = Chart.getLevel(id)
		if level.official and (level.world or level.theme or Config.defaultTheme) == worldId then
			count += 1
		end
	end
	return count
end

----------------------------------------------------------------------
-- Piezas
----------------------------------------------------------------------

local function disc(model, name, center, diameter, thickness, color, material, canCollide)
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = Enum.PartType.Cylinder
	part.Anchored = true
	part.CanCollide = canCollide ~= false
	part.Material = material or Enum.Material.SmoothPlastic
	part.Color = color
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	-- El cilindro de Roblox esta tumbado sobre X; girado 90 grados en Z
	-- queda de pie, con el diametro en el plano del suelo.
	part.Size = Vector3.new(thickness, diameter, diameter)
	part.CFrame = CFrame.new(center) * CFrame.Angles(0, 0, math.rad(90))
	part.Parent = model
	return part
end

-- Un bloque orientado: su eje X apunta en `dir`.
local function bar(model, name, center, dir, length, width, height, color, material)
	local part = Scenery.block(model, center, Vector3.new(length, height, width), color, 0, material)
	part.Name = name
	part.CFrame = CFrame.lookAt(center, center + dir) * CFrame.Angles(0, math.rad(90), 0)
	return part
end

-- Una cuna (WedgePart): la mitad de un prisma triangular.
local function wedge(model, color, size, cframe)
	local part = Instance.new("WedgePart")
	part.Anchored = true
	part.CanCollide = false
	part.Material = Enum.Material.SmoothPlastic
	part.Color = color
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Size = size
	part.CFrame = cframe
	part.Parent = model
	return part
end

-- Un prisma triangular (dos cunas espalda con espalda): piramide o montana.
local function prism(model, color, base, width, height, depth)
	for _, k in ipairs({ -1, 1 }) do
		wedge(model, color, Vector3.new(width, height, depth / 2),
			base * CFrame.new(0, height / 2, k * depth / 4) * CFrame.Angles(0, k == 1 and math.pi or 0, 0))
	end
end

-- Una plataforma redonda: tapa blanca fina sobre un cuerpo de color, con
-- la cara superior en y = top.
local function platform(model, name, center, diameter, bodyColor, bodyThickness)
	local thick = bodyThickness or 6
	disc(model, name .. "Body", center - Vector3.new(0, 0.6 + thick / 2, 0), diameter, thick, bodyColor)
	return disc(model, name, center - Vector3.new(0, 0.3, 0), diameter, 0.6, Lobby.theme.path)
end

-- Una pasarela recta entre dos puntos, a ras de las plataformas.
local function walkway(model, from, to, width)
	local dir = (to - from).Unit
	local length = (to - from).Magnitude
	local mid = (from + to) / 2
	bar(model, "WalkBody", mid - Vector3.new(0, 1.6, 0), dir, length, width, 2.2, Lobby.theme.edge).CanCollide = true
	local top = bar(model, "Walk", mid - Vector3.new(0, 0.3, 0), dir, length, width, 0.6, Lobby.theme.path)
	top.CanCollide = true
	return top
end

--[[
	La linea de color: desde una estacion hasta cerca del centro de la
	plaza, en zigzag dentro de su pasarela, con la regla de esquina de
	siempre (el tramo que termina se queda con la esquina). La forma sale
	de una semilla, para que cada linea zigzaguee distinto.
]]
local LINE_WIDTH = 1.5
local LINE_HEIGHT = 0.36

local function zigzag(model, start, toward, color, stopRadius, seed)
	local rng = Random.new(seed)
	local side = Vector3.new(-toward.Z, 0, toward.X)
	local pos = start
	local half = LINE_WIDTH / 2
	local sign = rng:NextNumber() < 0.5 and 1 or -1
	local y = Lobby.ORIGIN.Y + LINE_HEIGHT / 2 + 0.02

	local function segment(dir, length, first)
		local startOffset = first and -half or half
		local len = length + half - startOffset
		local mid = pos + dir * (startOffset + len / 2)
		local part = bar(model, "Line", Vector3.new(mid.X, y, mid.Z), dir, len, LINE_WIDTH, LINE_HEIGHT, color)
		part.CastShadow = false
		pos = pos + dir * length
	end

	local first = true
	for _ = 1, 40 do
		local remaining = (Lobby.ORIGIN - pos):Dot(toward) - stopRadius
		if remaining <= 0.5 then
			break
		end
		segment(toward, math.min(rng:NextNumber(5, 9), remaining), first)
		first = false
		if (Lobby.ORIGIN - pos):Dot(toward) - stopRadius > 3 then
			segment(side * sign, rng:NextNumber(1.8, 2.8), false)
			sign = -sign
		end
	end
	-- Remate: el ultimo cubo de la linea, como la cabeza.
	local head = Scenery.block(model, Vector3.new(pos.X, y, pos.Z) + toward * 0.2, Vector3.new(LINE_WIDTH, LINE_HEIGHT, LINE_WIDTH), color)
	head.CastShadow = false
end

-- Letrero flotante: placa oscura con borde cian y texto blanco.
local function sign(parent, text, subtext, offset)
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "Sign"
	billboard.Size = UDim2.new(0, 250, 0, subtext and 84 or 62)
	billboard.StudsOffset = offset or Vector3.new(0, 12, 0)
	billboard.MaxDistance = 220
	billboard.Parent = parent

	local plate = Instance.new("Frame")
	plate.BackgroundColor3 = SIGN_BG
	plate.BackgroundTransparency = 0.08
	plate.BorderSizePixel = 0
	plate.Size = UDim2.new(1, 0, 1, 0)
	plate.Parent = billboard
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = plate
	local stroke = Instance.new("UIStroke")
	stroke.Color = SIGN_STROKE
	stroke.Thickness = 2.5
	stroke.Transparency = 0.15
	stroke.Parent = plate

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(1, -16, 0, 44)
	title.Position = UDim2.new(0, 8, 0, subtext and 8 or 9)
	title.Font = Enum.Font.FredokaOne
	title.TextSize = 30
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.Text = text
	title.Parent = plate

	if subtext then
		local sub = Instance.new("TextLabel")
		sub.BackgroundTransparency = 1
		sub.Size = UDim2.new(1, -16, 0, 22)
		sub.Position = UDim2.new(0, 8, 0, 52)
		sub.Font = Enum.Font.GothamBold
		sub.TextSize = 14
		sub.TextColor3 = SIGN_STROKE
		sub.Text = subtext
		sub.Parent = plate
	end
	return billboard
end

-- Un ancla invisible con nombre, para que el cliente ponga algo encima.
local function anchor(model, name, position)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.Transparency = 1
	part.Size = Vector3.new(1, 1, 1)
	part.Position = position
	part.Parent = model
	return part
end

-- Pasarela y linea desde una estacion hasta la plaza.
local function connect(group, at, inward, platformRadius, lineStart, color, seed)
	local from = at + inward * (platformRadius - 2)
	local to = Lobby.ORIGIN - inward * (Lobby.PLAZA_RADIUS - 2)
	walkway(group, from, to, Lobby.WALK_WIDTH)
	zigzag(group, at + inward * lineStart, inward, color, 11, seed)
end

----------------------------------------------------------------------
-- Estaciones
----------------------------------------------------------------------

--[[
	El portal de un mundo: plataforma con los lados del suelo de ese mundo,
	un arco grande del color de su linea, el umbral del color de su cielo
	(el cliente lo hace respirar), su diamante flotando encima, el letrero
	con cuantos niveles y un tablon de records. Detras, lejos, el bioma.
]]
local function worldStation(model, station, index)
	local theme = Config.themes[station.id]
	local label = station.id
	for _, w in ipairs(Lobby.WORLDS) do
		if w.id == station.id then
			label = w.label
		end
	end
	local at, inward = Lobby.stationFrame(station)
	local sideways = Vector3.new(-inward.Z, 0, inward.X)
	local group = Instance.new("Model")
	group.Name = "Portal_" .. station.id
	group.Parent = model

	platform(group, "Platform", at, Lobby.PLATFORM_RADIUS * 2, theme.ground)

	-- El arco: pilares con base, chaflanes y dintel.
	local pillarH = 14
	local gap = 5.6
	local w = 1.8
	for _, k in ipairs({ -1, 1 }) do
		local foot = Scenery.block(group, at + sideways * (k * gap) + Vector3.new(0, 0.5, 0), Vector3.new(w + 1.2, 1, w + 1.2), theme.trail)
		foot.CFrame = CFrame.lookAt(foot.Position, foot.Position + inward)
		local p = Scenery.block(group, at + sideways * (k * gap) + Vector3.new(0, pillarH / 2, 0), Vector3.new(w, pillarH, w), theme.trail)
		p.CFrame = CFrame.lookAt(p.Position, p.Position + inward)
		p.CanCollide = true
		local c = Scenery.block(group, at, Vector3.new(w, 3.6, w), theme.trail)
		c.CFrame = CFrame.lookAt(at, at + inward) * CFrame.new(k * (gap - 1.2), pillarH + 1.2, 0) * CFrame.Angles(0, 0, math.rad(k * 45))
	end
	local lintel = Scenery.block(group, at + Vector3.new(0, pillarH + 2.4, 0), Vector3.new(gap * 2 - 2.4, w, w), theme.trail)
	lintel.CFrame = CFrame.lookAt(lintel.Position, lintel.Position + inward) * CFrame.Angles(0, math.rad(90), 0)

	local gate = Scenery.block(group, at + Vector3.new(0, (pillarH + 2.4) / 2, 0),
		Vector3.new(gap * 2 - w, pillarH + 1.6, 0.4), theme.fog, 0, Enum.Material.Neon)
	gate.Name = "Gate"
	gate.CFrame = CFrame.lookAt(gate.Position, gate.Position + inward)
	gate.Transparency = 0.35
	gate.CastShadow = false

	anchor(group, "PortalGem", lintel.Position + Vector3.new(0, 3.8, 0))

	local count = Lobby.levelCount(station.id)
	sign(lintel, label, count == 0 and "próximamente" or (count == 1 and "1 nivel" or count .. " niveles"), Vector3.new(0, 7.5, 0))

	-- Tablon de records, a un lado del arco; el cliente escribe encima.
	local boardAt = at + sideways * (gap + 6.5) + Vector3.new(0, 4.4, 0)
	local board = Scenery.block(group, boardAt, Vector3.new(7, 5, 0.5), SIGN_BG)
	board.Name = "Board"
	board.CFrame = CFrame.lookAt(boardAt, boardAt + inward) * CFrame.Angles(math.rad(-6), 0, 0)
	board.CanCollide = true
	local frame = Scenery.block(group, boardAt, Vector3.new(7.5, 5.5, 0.35), SIGN_STROKE, 0, Enum.Material.Neon)
	frame.CFrame = board.CFrame * CFrame.new(0, 0, 0.12)
	frame.Transparency = 0.25
	frame.CastShadow = false
	Scenery.block(group, boardAt - Vector3.new(0, 3.6, 0), Vector3.new(0.7, 3.4, 0.7), SIGN_BG)

	connect(group, at, inward, Lobby.PLATFORM_RADIUS, 4, theme.trail, index * 131)

	group:SetAttribute("World", station.id)
	return group
end

-- Cabina de DJ: mesa, dos tornamesas, mezcladora y dos parlantes.
local function djBooth(model, at, facing)
	local base = CFrame.lookAt(at, at + facing)
	local dark = Color3.fromRGB(46, 50, 62)
	local metal = Color3.fromRGB(150, 156, 170)

	local function place(size, color, offset, material)
		local p = Scenery.block(model, at, size, color, 0, material)
		p.CFrame = base * CFrame.new(offset)
		return p
	end

	place(Vector3.new(9, 3, 3.4), dark, Vector3.new(0, 1.5, 0)).CanCollide = true
	place(Vector3.new(9.4, 0.3, 3.8), metal, Vector3.new(0, 3.15, 0))
	for _, k in ipairs({ -1, 1 }) do
		local deck = disc(model, "Deck", at, 2.6, 0.3, Color3.fromRGB(20, 22, 28), nil, false)
		deck.CFrame = base * CFrame.new(k * 2.9, 3.45, 0) * CFrame.Angles(0, 0, math.rad(90))
		local pin = disc(model, "Pin", at, 0.5, 0.4, metal, nil, false)
		pin.CFrame = base * CFrame.new(k * 2.9, 3.6, 0) * CFrame.Angles(0, 0, math.rad(90))
	end
	place(Vector3.new(2.2, 0.35, 2.2), Color3.fromRGB(70, 74, 90), Vector3.new(0, 3.45, 0))
	for i = -1, 1 do
		place(Vector3.new(0.3, 0.25, 0.9), Lobby.theme.corner, Vector3.new(i * 0.6, 3.75, 0), Enum.Material.Neon)
	end
	-- Parlantes a los lados, con el cono al frente y un anillo que brilla.
	for _, k in ipairs({ -1, 1 }) do
		place(Vector3.new(3, 6, 3), dark, Vector3.new(k * 7.2, 3, -0.4)).CanCollide = true
		local cone = disc(model, "Cone", at, 2.2, 0.3, Color3.fromRGB(90, 94, 110), nil, false)
		cone.CFrame = base * CFrame.new(k * 7.2, 3.8, 1.2) * CFrame.Angles(0, math.rad(90), 0)
		local ring = disc(model, "Ring", at, 1.2, 0.35, Lobby.theme.trail, Enum.Material.Neon, false)
		ring.CFrame = base * CFrame.new(k * 7.2, 1.6, 1.2) * CFrame.Angles(0, math.rad(90), 0)
	end
end

-- Un piano: teclas blancas en fila y las negras encima, como en el nivel
-- del piano de la referencia.
local function piano(model, at, facing, keys)
	local base = CFrame.lookAt(at, at + facing)
	local keyW, keyL, keyH = 1.7, 7, 0.6
	local total = keys * (keyW + 0.15)
	for i = 1, keys do
		local x = -total / 2 + (i - 0.5) * (keyW + 0.15)
		local key = Scenery.block(model, at, Vector3.new(keyW, keyH, keyL), Lobby.theme.path)
		key.CFrame = base * CFrame.new(x, keyH / 2, 0)
		key.CanCollide = true
	end
	-- Negras: entre teclas, siguiendo el patron de un piano (sin negra
	-- entre mi-fa ni si-do).
	local pattern = { true, true, false, true, true, true, false }
	for i = 1, keys - 1 do
		if pattern[((i - 1) % 7) + 1] then
			local x = -total / 2 + i * (keyW + 0.15)
			local black = Scenery.block(model, at, Vector3.new(1, 0.7, keyL * 0.6), Color3.fromRGB(28, 30, 40))
			black.CFrame = base * CFrame.new(x, keyH + 0.35, -keyL * 0.2)
		end
	end
end

local function musicStation(model, station, index)
	local at, inward = Lobby.stationFrame(station)
	local sideways = Vector3.new(-inward.Z, 0, inward.X)
	local group = Instance.new("Model")
	group.Name = "Station_musica"
	group.Parent = model

	platform(group, "Platform", at, Lobby.PLATFORM_RADIUS * 2 + 4, station.color)

	-- La cabina mira a la plaza; el piano cruza por delante, a un lado.
	djBooth(group, at - inward * 6, inward)
	piano(group, at + inward * 5 + sideways * 1, inward, 14)
	sign(anchor(group, "StationSign", at + Vector3.new(0, 1, 0)), station.label, "cabina y piano", Vector3.new(0, 13, 0))

	connect(group, at, inward, Lobby.PLATFORM_RADIUS + 2, 12, station.color, index * 131)
	return group
end

-- La mesa de dibujo del editor: un tablero grande con un nivel dibujado
-- en lineas de colores, y cubos apilados al lado.
local function communityStation(model, station, index)
	local at, inward = Lobby.stationFrame(station)
	local sideways = Vector3.new(-inward.Z, 0, inward.X)
	local group = Instance.new("Model")
	group.Name = "Station_comunidad"
	group.Parent = model

	platform(group, "Platform", at, Lobby.PLATFORM_RADIUS * 2 + 4, station.color)

	-- El tablero, inclinado, mirando a la plaza.
	local boardAt = at - inward * 3 + Vector3.new(0, 4.6, 0)
	local base = CFrame.lookAt(boardAt, boardAt + inward) * CFrame.Angles(math.rad(-14), 0, 0)
	local board = Scenery.block(group, boardAt, Vector3.new(12, 7, 0.6), Lobby.theme.path)
	board.CFrame = base
	board.CanCollide = true
	local frame = Scenery.block(group, boardAt, Vector3.new(12.6, 7.6, 0.4), station.color)
	frame.CFrame = base * CFrame.new(0, 0, 0.14)
	for _, k in ipairs({ -1, 1 }) do
		local leg = Scenery.block(group, boardAt, Vector3.new(0.7, 8.4, 0.7), Color3.fromRGB(122, 82, 52))
		leg.CFrame = CFrame.new(boardAt + sideways * (k * 5.2) - Vector3.new(0, 4.2, 0) - inward * 1.2) * CFrame.Angles(math.rad(-10), 0, 0)
	end

	-- El plano: tres lineas de colores en zigzag sobre el tablero.
	local rng = Random.new(index * 17)
	local colors = { Config.themes.bosque.trail, Config.themes.cueva.trail, Config.themes.noche.corner }
	for c, color in ipairs(colors) do
		local x, y = -5 + rng:NextNumber(0, 1.5), -2.6 + (c - 1) * 1.6
		for s = 1, 6 do
			local horizontal = s % 2 == 1
			local len = horizontal and rng:NextNumber(1.6, 3) or rng:NextNumber(0.8, 1.6)
			local seg = Scenery.block(group, boardAt, Vector3.new(horizontal and len or 0.3, horizontal and 0.3 or len, 0.2), color)
			seg.CFrame = base * CFrame.new(x + (horizontal and len / 2 or 0), y + (horizontal and 0 or len / 2), -0.4)
			seg.CastShadow = false
			if horizontal then
				x += len
			else
				y += len
			end
		end
	end

	-- Cubos apilados a un lado.
	local stackAt = at + sideways * 9 - inward * 2
	local height = 0
	for _, s in ipairs({ 3, 2.2, 1.5 }) do
		local cube = Scenery.block(group, stackAt + Vector3.new(0, height + s / 2, 0), Vector3.new(s, s, s), station.color, rng:NextNumber(0, 45))
		cube.CanCollide = true
		height += s
	end
	sign(anchor(group, "StationSign", at + Vector3.new(0, 1, 0)), station.label, "crea y comparte niveles", Vector3.new(0, 13, 0))

	connect(group, at, inward, Lobby.PLATFORM_RADIUS + 2, 9, station.color, index * 131)
	return group
end

--[[
	El bioma de un mundo: un pedazo grande de ese lugar, mas alla de su
	portal y un poco mas bajo, con su suelo y mucho de su paisaje. Es lo
	que asoma en las esquinas de la referencia.
]]
local function biome(model, station, index)
	local theme = Config.themes[station.id]
	local dir = dirOf(station.angle)
	local side = Vector3.new(-dir.Z, 0, dir.X)
	local center = Lobby.ORIGIN + dir * Lobby.BIOME_DISTANCE - Vector3.new(0, 3, 0)
	local group = Instance.new("Model")
	group.Name = "Biome_" .. station.id
	group.Parent = model

	local rng = Random.new(index * 7919)
	local lobes = {
		{ center, 52 }, { center + side * 22 + dir * 8, 36 }, { center - side * 20 + dir * 12, 32 }, { center - dir * 14 + side * 6, 30 },
	}
	for i, lobe in ipairs(lobes) do
		disc(group, "Ground" .. i, lobe[1] - Vector3.new(0, 4, 0), lobe[2], 8, theme.ground)
		disc(group, "Cliff" .. i, lobe[1] - Vector3.new(0, 10, 0), lobe[2] * 0.8, 5, theme.edge, nil, false)
	end

	local function spot()
		local lobe = lobes[rng:NextInteger(1, #lobes)]
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(0, lobe[2] / 2 - 4)
		return lobe[1] + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
	end

	for _ = 1, 18 do
		Scenery.prop(group, spot(), rng, theme)
	end
	if station.id == "bosque" then
		for _ = 1, 4 do
			Scenery.tree(group, spot(), rng, theme, Color3.fromRGB(232, 76, 70))
		end
		for _ = 1, 14 do
			Scenery.flowers(group, spot(), rng, theme)
		end
		for _ = 1, 6 do
			Scenery.bush(group, spot(), rng, theme)
		end
	elseif station.id == "desierto" then
		for _ = 1, 3 do
			local p = spot()
			local s = rng:NextNumber(10, 16)
			prism(group, Scenery.tint(theme.ground, -0.1), CFrame.new(p) * CFrame.Angles(0, rng:NextNumber(0, math.pi), 0), s, s * 0.8, s)
		end
	end
	return group
end

-- Una montana lejana: un prisma triangular palido, que la niebla desdibuja.
local function mountain(model, angle, height, width, rng)
	local dir = dirOf(angle)
	local center = Lobby.ORIGIN + dir * Lobby.MOUNTAIN_DISTANCE - Vector3.new(0, 20, 0)
	local color = Color3.fromRGB(196, 200, 232):Lerp(Lobby.theme.fog, rng:NextNumber(0.1, 0.35))
	prism(model, color, CFrame.lookAt(center, center + dir), width * 1.4, height, width)
end

-- El tablero de records del centro: de pie sobre un pedestal, con marco
-- que brilla, legible por las dos caras. El cliente escribe encima.
local function centerBoard(model)
	local top = Lobby.ORIGIN
	disc(model, "Step", top + Vector3.new(0, 0.25, 0), 20, 0.5, Lobby.theme.pathAlt)
	disc(model, "Pedestal", top + Vector3.new(0, 1.1, 0), 15, 1.6, Lobby.theme.edge)
	disc(model, "PedestalTop", top + Vector3.new(0, 2, 0), 14.4, 0.2, Lobby.theme.path, nil, false)

	local boardAt = top + Vector3.new(0, 7.2, 0)
	local board = Scenery.block(model, boardAt, Vector3.new(13, 8, 0.6), SIGN_BG)
	board.Name = "RecordsBoard"
	board.CFrame = CFrame.lookAt(boardAt, boardAt + Vector3.new(0, 0, 1))
	board.CanCollide = true
	local frame = Scenery.block(model, boardAt, Vector3.new(13.6, 8.6, 0.4), SIGN_STROKE, 0, Enum.Material.Neon)
	frame.Name = "RecordsFrame"
	frame.CFrame = board.CFrame
	frame.Transparency = 0.3
	frame.CastShadow = false
	local post = Scenery.block(model, top + Vector3.new(0, 2.6, 0), Vector3.new(1.2, 1.4, 1.2), SIGN_BG)
	post.CanCollide = true
	anchor(model, "GemAnchor", boardAt + Vector3.new(0, 7, 0))
end

----------------------------------------------------------------------
-- El hub
----------------------------------------------------------------------

function Lobby.build(parent)
	local model = Instance.new("Model")
	model.Name = "Lobby"

	local top = Lobby.ORIGIN
	local theme = Lobby.theme

	-- La plaza: tapa blanca sobre un cuerpo menta, con una raiz debajo
	-- para que flote.
	platform(model, "Plaza", top, Lobby.PLAZA_RADIUS * 2, theme.edge, 7)
	disc(model, "PlazaRoot", top - Vector3.new(0, 11.5, 0), Lobby.PLAZA_RADIUS * 1.3, 8, Scenery.tint(theme.edge, -0.08), nil, false)
	disc(model, "PlazaRing", top + Vector3.new(0, 0.06, 0), Lobby.PLAZA_RADIUS * 2 - 4, 0.12, theme.pathAlt, nil, false)

	centerBoard(model)

	for i, station in ipairs(Lobby.STATIONS) do
		if station.kind == "world" then
			worldStation(model, station, i)
			biome(model, station, i)
		elseif station.kind == "music" then
			musicStation(model, station, i)
		elseif station.kind == "community" then
			communityStation(model, station, i)
		end
	end

	local rng = Random.new(2024)
	-- Montanas al norte y al sur, entre los biomas.
	mountain(model, 90, 110, 150, rng)
	mountain(model, 270, 95, 130, rng)
	mountain(model, 105, 80, 100, rng)
	mountain(model, 255, 70, 90, rng)

	--[[
		Formas que flotan entre las plataformas: cubos apoyados en un
		vertice, cunas y esferas de colores pastel. El cliente las hace
		girar y flotar; aqui se guarda su sitio como atributo.
	]]
	local occupied = { { top, Lobby.PLAZA_RADIUS } }
	for _, station in ipairs(Lobby.STATIONS) do
		table.insert(occupied, { (Lobby.stationFrame(station)), Lobby.PLATFORM_RADIUS + 3 })
	end
	local placed = 0
	for _ = 1, 200 do
		if placed >= 22 then
			break
		end
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(30, 110)
		local p = top + Vector3.new(math.cos(a) * r, rng:NextNumber(3, 16), math.sin(a) * r)
		local free = true
		for _, o in ipairs(occupied) do
			local d = (Vector3.new(p.X, 0, p.Z) - Vector3.new(o[1].X, 0, o[1].Z)).Magnitude
			if d < o[2] + 4 then
				free = false
				break
			end
		end
		-- Tampoco encima de las pasarelas: un abanico de 7 grados sobre
		-- cada estacion.
		for _, station in ipairs(Lobby.STATIONS) do
			local d = math.abs((a - math.rad(station.angle) + math.pi) % (2 * math.pi) - math.pi)
			if d < math.rad(7) and r < Lobby.WORLD_DISTANCE then
				free = false
			end
		end
		if free then
			placed += 1
			local color = FLOATER_COLORS[rng:NextInteger(1, #FLOATER_COLORS)]
			local s = rng:NextNumber(2.4, 5)
			local kind = rng:NextInteger(1, 3)
			local part
			if kind == 1 then
				part = Scenery.block(model, p, Vector3.new(s, s, s), color)
				part.CFrame = CFrame.new(p) * PathBuilder.DIAMOND_TILT
			elseif kind == 2 then
				part = wedge(model, color, Vector3.new(s, s * 1.1, s), CFrame.new(p) * CFrame.Angles(0, rng:NextNumber(0, math.pi), 0))
			else
				part = Scenery.block(model, p, Vector3.new(s, s, s), color)
				part.Shape = Enum.PartType.Ball
			end
			part.Name = "Floater"
			part.CastShadow = false
			part:SetAttribute("Base", part.CFrame)
			part:SetAttribute("Spin", rng:NextNumber(0.2, 0.6) * (rng:NextNumber() < 0.5 and -1 or 1))
			part:SetAttribute("Phase", rng:NextNumber(0, math.pi * 2))
		end
	end

	-- Donde aparece quien entra por primera vez: al sur de la plaza,
	-- mirando al tablero.
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Anchored = true
	spawn.CanCollide = false
	spawn.Transparency = 1
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Size = Vector3.new(8, 1, 8)
	spawn.CFrame = Lobby.spawnFrame(nil) - Vector3.new(0, 3, 0)
	spawn.Parent = model

	model.Parent = parent
	return model
end

----------------------------------------------------------------------
-- Vida (cliente)
----------------------------------------------------------------------

function Lobby.buildLife(parent, lobbyModel)
	local model = Instance.new("Model")
	model.Name = "LobbyLife"
	local items = {}
	local rng = Random.new(77)
	local top = Lobby.ORIGIN

	-- Mariposas sobre la plaza y las pasarelas, de los colores del hub.
	for i = 1, 12 do
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(6, Lobby.STATION_DISTANCE)
		Scenery.butterfly(model, items, top + Vector3.new(math.cos(a) * r, rng:NextNumber(2, 4), math.sin(a) * r), rng, FLOATER_COLORS[(i % #FLOATER_COLORS) + 1])
	end

	-- Nubes por debajo de las plataformas (todo flota) y unas pocas altas.
	for _ = 1, 12 do
		local z = top.Z + rng:NextNumber(-200, 200)
		Scenery.cloud(model, items, rng, top.X - 230, top.X + 230, z, top.Y - rng:NextNumber(16, 40))
	end
	for _ = 1, 5 do
		local z = top.Z + rng:NextNumber(-180, 180)
		Scenery.cloud(model, items, rng, top.X - 230, top.X + 230, z, top.Y + rng:NextNumber(45, 70))
	end

	local function spinningGem(at, size, color, speed)
		local gem = Scenery.block(model, at.Position, Vector3.new(size, size, size), color, 0, Enum.Material.Neon)
		gem.CastShadow = false
		local phase = rng:NextNumber(0, math.pi * 2)
		table.insert(items, {
			update = function(now)
				gem.CFrame = CFrame.new(at.Position + Vector3.new(0, math.sin(now * 1.4 + phase) * 0.35, 0))
					* CFrame.Angles(0, now * speed + phase, 0) * PathBuilder.DIAMOND_TILT
			end,
		})
	end

	if lobbyModel then
		for _, obj in ipairs(lobbyModel:GetDescendants()) do
			if obj.Name == "GemAnchor" then
				spinningGem(obj, 3.6, Lobby.theme.corner, 0.9)
			elseif obj.Name == "Gate" then
				local phase = rng:NextNumber(0, math.pi * 2)
				table.insert(items, {
					update = function(now)
						obj.Transparency = 0.3 + math.sin(now * 1.8 + phase) * 0.12
					end,
				})
			elseif obj.Name == "PortalGem" then
				local worldId = obj.Parent and obj.Parent:GetAttribute("World")
				local worldTheme = worldId and Config.themes[worldId] or Lobby.theme
				spinningGem(obj, 2.4, worldTheme.corner, 1.3)
			elseif obj.Name == "Floater" then
				local base = obj:GetAttribute("Base")
				local spin = obj:GetAttribute("Spin") or 0.3
				local phase = obj:GetAttribute("Phase") or 0
				if typeof(base) == "CFrame" then
					table.insert(items, {
						update = function(now)
							obj.CFrame = CFrame.new(0, math.sin(now * 0.7 + phase) * 0.9, 0) * base * CFrame.Angles(0, now * spin, 0)
						end,
					})
				end
			elseif obj.Name == "RecordsBoard" or obj.Name == "RecordsFrame" then
				-- El tablero central gira despacio, para leerse desde todos lados.
				local pos = obj.Position
				table.insert(items, {
					update = function(now)
						obj.CFrame = CFrame.new(pos) * CFrame.Angles(0, now * 0.25, 0)
					end,
				})
			end
		end
	end

	model.Parent = parent
	Scenery.animate(model, items)
	return model
end

return Lobby
