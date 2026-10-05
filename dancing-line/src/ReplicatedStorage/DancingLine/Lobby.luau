--[[
	Lobby
	El hub donde los jugadores se encuentran con su avatar antes de jugar.
	Es un PARQUE MUSICAL (rehecho el 05/10/2026, ver README "El lobby, un
	parque"): todo a ras del cesped, la PLAZA DEL TOCADISCOS en el centro,
	enmarcada por setos con flores, y nueve SALAS en parcelas alrededor,
	unidas por calles con bordillo, faroles y bancas; fuera, una avenida de
	cerezos y arboles de cubos, el lago con su muelle, globos en el cielo y
	las montanas. El decorado sale de la biblioteca Decor (solo lo que
	combina con un parque pastel):

	  - 4 salas de mundo (en las diagonales): arco de entrada del color de
	    la linea del mundo, un PEDESTAL por nivel con un circulo delante
	    (pisarlo abre ese nivel) y el tablero de records del mundo;
	  - Tienda de lineas (norte), Pista de baile y musica (este), Desafio
	    diario y Taller (sur), Salon de la fama (oeste).

	Todo va sobre una rejilla de U studs (las islas, las pasarelas y lo
	que hay encima caen en multiplos de U), asi que nada se cruza ni
	parpadea. Las coordenadas de la rejilla son las de la maqueta: (gx, gy)
	de 0 a 40, con el centro de la plaza en (20, 20).

	Como todo lo demas, es datos: los mundos salen de Config.themes y los
	niveles de Chart; servidor y cliente leen lo mismo. El servidor arma la
	geometria (build), sobre la que caminan los personajes; cada cliente
	arma encima lo que se mueve (buildLife: el disco que gira, las baldosas
	que laten, la pista de baile, la linea viva que se dibuja sola, gemas,
	nubes, mariposas) y escribe tableros y letreros. Lo animado nunca viaja
	por la red.

	Vive lejos del origen en horizontal (no en altura: la Atmosphere de
	Roblox se adelgaza al subir y el cielo se vuelve azul), para no cruzarse
	con los niveles, que cada cliente construye en el origen hacia +X +Z.
]]

local Config = require(script.Parent.Config)
local Scenery = require(script.Parent.Scenery)
local PathBuilder = require(script.Parent.PathBuilder)
local Decor = require(script.Parent.Decor)
local Chart = require(script.Parent.Chart)

local Lobby = {}

Lobby.ORIGIN = Vector3.new(-2600, 0, -2600)

-- Lado de una celda de la rejilla, en studs. 40 celdas = 240 studs de
-- punta a punta: grande, pero con el boton Jugar nadie tiene que caminar.
Lobby.U = 6
Lobby.WALK_WIDTH = 2 -- en celdas
Lobby.MOUNTAIN_DISTANCE = 330
-- Pedestales por sala de mundo (los niveles que no caben se juegan desde
-- el menu).
Lobby.SLOTS = 6

-- Un mundo es un tema con nombre visible.
Lobby.WORLDS = {
	{ id = "bosque", label = "Bosque" },
	{ id = "noche", label = "Noche" },
	{ id = "cueva", label = "Cueva" },
	{ id = "desierto", label = "Desierto" },
}

--[[
	Las salas: su rectangulo en la rejilla, que son y sus colores. Las de
	mundo tienen el color de su tema; las demas, el suyo (tapa en dos
	tonos y lado), los de la maqueta.
]]
local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
Lobby.ROOMS = {
	{ id = "plaza", kind = "plaza", rect = { 14, 14, 26, 26 } },
	{ id = "bosque", kind = "world", rect = { 1, 1, 11, 11 } },
	{ id = "noche", kind = "world", rect = { 29, 1, 39, 11 } },
	{ id = "cueva", kind = "world", rect = { 29, 29, 39, 39 } },
	{ id = "desierto", kind = "world", rect = { 1, 29, 11, 39 } },
	{ id = "tienda", kind = "shop", label = "Tienda", sub = "líneas, estelas y más", rect = { 15, 1, 25, 9 },
		colors = { rgb(255, 214, 226), rgb(255, 194, 212), rgb(242, 138, 178) } },
	{ id = "baile", kind = "music", label = "Pista y música", sub = "escucha las canciones", rect = { 31, 15, 39, 25 },
		colors = { rgb(233, 226, 255), rgb(220, 210, 255), rgb(156, 123, 234) } },
	{ id = "desafio", kind = "daily", label = "Desafío diario", sub = "un reto nuevo cada día", rect = { 14, 31, 21, 39 },
		colors = { rgb(255, 240, 194), rgb(255, 230, 160), rgb(227, 154, 18) } },
	{ id = "taller", kind = "community", label = "Taller", sub = "crea y comparte niveles", rect = { 23, 31, 28, 36 },
		colors = { rgb(217, 245, 240), rgb(198, 238, 231), rgb(70, 205, 190) } },
	{ id = "fama", kind = "fame", label = "Salón de la fama", sub = "los mejores", rect = { 1, 15, 9, 25 },
		colors = { rgb(221, 246, 255), rgb(200, 238, 255), rgb(59, 184, 208) } },
}

-- Pasarelas rectas (rectangulos en la rejilla) y diagonales (de esquina
-- de la plaza a esquina de la sala de mundo).
Lobby.WALKS = {
	{ 19, 9, 21, 14 }, { 26, 19, 31, 21 }, { 16.5, 26, 18.5, 31 }, { 24.5, 26, 26, 31 }, { 9, 19, 14, 21 },
}
Lobby.DIAGONALS = {
	bosque = { { 14, 14 }, { 11, 11 } }, noche = { { 26, 14 }, { 29, 11 } },
	cueva = { { 26, 26 }, { 29, 29 } }, desierto = { { 14, 26 }, { 11, 29 } },
}

-- Cielo menta arriba y durazno en el horizonte, como la referencia;
-- plataformas blancas con los lados menta.
Lobby.theme = {
	ground = rgb(150, 216, 202),
	fog = rgb(214, 240, 232),
	skyDecay = rgb(255, 224, 206),
	ambient = rgb(184, 190, 184),
	path = rgb(242, 244, 248),
	pathAlt = rgb(222, 228, 236),
	route = rgb(232, 236, 242),
	edge = rgb(122, 196, 184),
	trail = rgb(255, 110, 146),
	corner = rgb(255, 208, 96),
	props = "bosque",
}

-- El lobby de noche (modo oscuro): cielo violeta oscuro, luz baja y fria;
-- lo de neon (lineas, gemas, baldosas) brilla mas. La geometria es la
-- misma: solo cambia la luz, en el cliente de quien lo eligio.
Lobby.nightTheme = table.clone(Lobby.theme)
Lobby.nightTheme.fog = rgb(24, 22, 46)
Lobby.nightTheme.skyDecay = rgb(62, 40, 90)
Lobby.nightTheme.ambient = rgb(92, 98, 138)
Lobby.nightTheme.brightness = 0.9

function Lobby.themeFor(dark)
	return dark and Lobby.nightTheme or Lobby.theme
end

-- Los letreros: placa oscura con borde cian y texto blanco.
local SIGN_BG = rgb(34, 58, 72)
local SIGN_STROKE = rgb(110, 232, 255)

-- Formas que flotan: pasteles saturados.
local FLOATER_COLORS = {
	rgb(70, 205, 190), rgb(255, 120, 150), rgb(255, 150, 80),
	rgb(255, 210, 90), rgb(160, 120, 240), rgb(90, 160, 255),
}
local BEAT_COLORS = { rgb(240, 82, 66), rgb(255, 200, 70), rgb(124, 207, 188), rgb(90, 230, 255) }

-- De la rejilla al mundo: (gx, gy) a una posicion a altura y.
function Lobby.at(gx, gy, y)
	return Lobby.ORIGIN + Vector3.new((gx - 20) * Lobby.U, y or 0, (gy - 20) * Lobby.U)
end

function Lobby.room(id)
	for _, room in ipairs(Lobby.ROOMS) do
		if room.id == id then
			return room
		end
	end
	return nil
end

-- Centro de una sala (en el suelo) y la direccion hacia la plaza.
function Lobby.roomFrame(room)
	local r = room.rect
	local center = Lobby.at((r[1] + r[3]) / 2, (r[2] + r[4]) / 2)
	local toward = Lobby.ORIGIN - center
	toward = toward.Magnitude > 0 and Vector3.new(toward.X, 0, toward.Z).Unit or Vector3.new(0, 0, 1)
	return center, toward
end

local function worldLabel(id)
	for _, w in ipairs(Lobby.WORLDS) do
		if w.id == id then
			return w.label
		end
	end
	return id
end

-- Los niveles del juego que transcurren en un mundo, en orden: los de la
-- carpeta Levels y despues los oficiales del editor.
function Lobby.levelsOf(worldId)
	local list = {}
	for _, id in ipairs(Chart.listLevels()) do
		local level = Chart.getLevel(id)
		if (level.theme or Config.defaultTheme) == worldId then
			table.insert(list, id)
		end
	end
	for _, id in ipairs(Chart.listRegistered()) do
		local level = Chart.getLevel(id)
		if level.official and (level.world or level.theme or Config.defaultTheme) == worldId then
			table.insert(list, id)
		end
	end
	return list
end

function Lobby.levelCount(worldId)
	return #Lobby.levelsOf(worldId)
end

-- Donde estan los pedestales de una sala de mundo: en arco, del lado
-- opuesto a la entrada, mirando al centro de la sala.
function Lobby.pedestalSpots(room)
	local center, toward = Lobby.roomFrame(room)
	local spots = {}
	local back = -toward
	local baseAngle = math.atan2(back.Z, back.X)
	for i = 1, Lobby.SLOTS do
		local a = baseAngle + math.rad(-75 + 150 * (i - 1) / (Lobby.SLOTS - 1))
		local at = center + Vector3.new(math.cos(a), 0, math.sin(a)) * (3.3 * Lobby.U)
		local inward = (center - at).Unit
		table.insert(spots, { at = at, pad = at + inward * (1.15 * Lobby.U), inward = inward })
	end
	return spots
end

--[[
	Donde aparece cada uno. Sin mundo: en la plaza, al sur del disco,
	mirando al centro. Volviendo de un mundo: en su sala, entre la entrada
	y los pedestales, mirando a los pedestales.
]]
function Lobby.spawnFrame(worldId)
	local room = worldId and Lobby.room(worldId)
	if room and room.kind == "world" then
		local center, toward = Lobby.roomFrame(room)
		local pos = center + toward * (1.2 * Lobby.U) + Vector3.new(0, 3.5, 0)
		return CFrame.lookAt(pos, pos - toward)
	end
	local pos = Lobby.at(20, 25, 3.5)
	return CFrame.lookAt(pos, Lobby.at(20, 20, 3.5))
end

--[[
	Disparadores: { id, kind, center, reach, world?, levelId? }. Los lee el
	cliente de la plaza construida (las partes con atributo Trigger), para
	que el pedestal y su nivel salgan del mismo sitio que la geometria.
]]
function Lobby.triggers(model)
	local list = {}
	if not model then
		return list
	end
	for _, part in ipairs(model:GetDescendants()) do
		local kind = part:IsA("BasePart") and part:GetAttribute("Trigger")
		if kind then
			table.insert(list, {
				id = part:GetAttribute("TriggerId") or kind,
				kind = kind,
				center = part.CFrame.Position + Vector3.new(0, 3, 0),
				reach = part:GetAttribute("Reach") or 4,
				world = part:GetAttribute("World"),
				levelId = part:GetAttribute("LevelId"),
			})
		end
	end
	return list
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

-- Si un punto (en el mundo) cae dentro de alguna parcela.
local function inPlot(p, margin)
	local gx, gy = (p.X - Lobby.ORIGIN.X) / Lobby.U + 20, (p.Z - Lobby.ORIGIN.Z) / Lobby.U + 20
	margin = margin or 0
	for _, room in ipairs(Lobby.ROOMS) do
		local r = room.rect
		if gx > r[1] - margin and gx < r[3] + margin and gy > r[2] - margin and gy < r[4] + margin then
			return true
		end
	end
	return false
end

local CURB = rgb(206, 212, 222)

-- Un diseno de la biblioteca Decor, con semilla fija (el lobby sale
-- siempre igual) y la paleta que se le diga.
local decorSeed = 0
local function decor(id, parent, cf, opts)
	decorSeed += 1
	opts = table.clone(opts or {})
	opts.seed = opts.seed or (9000 + decorSeed * 37)
	return Decor.spawn(id, parent, cf, opts)
end

--[[
	La FAROLA del parque (nueva, hecha para el lobby): pie, poste, farol de
	luz calida y sombrerete. Cuatro partes: hay unas veinte, y la de la
	biblioteca (trece partes) era demasiado para tantas.
]]
local LAMP_METAL = rgb(70, 76, 96)
local function streetLamp(model, at)
	local lamp = Instance.new("Model")
	lamp.Name = "Lamp"
	Scenery.block(lamp, at + Vector3.new(0, 0.3, 0), Vector3.new(1.2, 0.6, 1.2), LAMP_METAL)
	Scenery.block(lamp, at + Vector3.new(0, 4, 0), Vector3.new(0.45, 7.4, 0.45), LAMP_METAL)
	Scenery.block(lamp, at + Vector3.new(0, 8.3, 0), Vector3.new(1.1, 1.3, 1.1), rgb(255, 236, 190), 0, Enum.Material.Neon)
	Scenery.block(lamp, at + Vector3.new(0, 9.1, 0), Vector3.new(1.6, 0.35, 1.6), LAMP_METAL, 45)
	lamp.Parent = model
	return lamp
end

--[[
	Una CALLE recta entre dos puntos: el firme (un pelo por debajo de las
	parcelas, para que donde se meten en ellas no se vea), dos bordillos,
	faroles a ritmo fijo alternando de lado y, en las largas, una banca a
	media calle. Solo sobre el cesped (no dentro de las parcelas). Asi las
	calles se leen como calles y el parque tiene orden.
]]
local function walkway(model, from, to, width)
	local dir = (to - from).Unit
	local length = (to - from).Magnitude
	local mid = (from + to) / 2
	local side = Vector3.new(-dir.Z, 0, dir.X)
	local top = bar(model, "Walk", mid - Vector3.new(0, 0.38, 0), dir, length, width, 0.7, Lobby.theme.path)
	top.CanCollide = true
	for _, k in ipairs({ -1, 1 }) do
		local curb = bar(model, "Curb", mid + side * (k * (width / 2 + 0.3)) - Vector3.new(0, 0.36, 0), dir, length, 0.6, 0.7, CURB)
		curb.CastShadow = false
	end
	-- Faroles cada 16 studs, alternando de lado; solo donde hay cesped.
	local count = 0
	local d = 6
	while d < length - 4 do
		local at = from + dir * d
		local k = (count % 2 == 0) and 1 or -1
		local spot = at + side * (k * (width / 2 + 1.6))
		if not inPlot(spot, 0.3) then
			streetLamp(model, Vector3.new(spot.X, Lobby.ORIGIN.Y, spot.Z))
			count += 1
		end
		d += 16
	end
	-- En las calles largas (las diagonales), una banca a media calle,
	-- mirando a la calle, del lado sin farol.
	local benchAt = mid + side * (-(width / 2 + 2.4))
	if length > 40 and not inPlot(benchAt, 0.3) then
		local p = Vector3.new(benchAt.X, Lobby.ORIGIN.Y, benchAt.Z)
		decor("banca", model, CFrame.lookAt(p, p + side), { palette = "bosque", yaw = 0 })
	end
	return top
end

-- Letrero flotante: placa oscura con borde cian y texto blanco.
local function sign(parent, text, subtext, offset, facing, hang)
	--[[
		Los letreros ya no son carteles de pantalla flotando en el aire:
		son un CARTEL DE PARQUE de verdad, una tabla de madera clavada en
		un poste, un poco inclinada hacia quien llega, con el texto grabado
		encima (SurfaceGui). Al ser un objeto del mundo, se achica con la
		distancia como todo lo demas y deja de comerse la plaza.
	]]
	local at = parent:IsA("BasePart") and parent.CFrame.Position or Vector3.zero

	--[[
		Hacia donde MIRA el cartel. Esto es lo que fallaba antes: la tabla
		se ponia siempre con la misma orientacion del mundo, asi que la
		mitad de los carteles daban la espalda a quien llegaba. Un cartel
		mira a quien viene, y a la plaza se viene del centro.
	]]
	local dir = facing
	if typeof(dir) ~= "Vector3" or dir.Magnitude < 0.01 then
		dir = Lobby.ORIGIN - at
		dir = Vector3.new(dir.X, 0, dir.Z)
	end
	dir = dir.Magnitude < 0.01 and Vector3.new(0, 0, 1) or dir.Unit

	local w, h = 11, subtext and 3.8 or 2.7
	local boardAt
	if hang then
		boardAt = at + (offset or Vector3.new(0, 6, 0))
	else
		-- Plantado en el suelo: poste y tabla a la altura de la vista.
		local postH = 5.2
		local post = Scenery.block(parent, at + Vector3.new(0, postH / 2, 0), Vector3.new(0.5, postH, 0.5), rgb(126, 92, 62), 0, Enum.Material.Wood)
		post.Name = "SignPost"
		post.CastShadow = false
		post.CanCollide = false
		boardAt = at + Vector3.new(0, postH + h / 2 - 0.3, 0)
	end

	local board = Scenery.block(parent, boardAt, Vector3.new(w, h, 0.4), rgb(240, 212, 166), 0, Enum.Material.Wood)
	board.Name = "SignBoard"
	board.CastShadow = false
	board.CanCollide = false
	board.CFrame = CFrame.lookAt(boardAt, boardAt + dir) * CFrame.Angles(math.rad(-8), 0, 0)

	-- Marco mas oscuro: le da peso de tabla, no de pegatina.
	for _, borde in ipairs({
		{ Vector3.new(w + 0.7, 0.45, 0.55), CFrame.new(0, -h / 2 - 0.1, 0) },
		{ Vector3.new(w + 0.7, 0.45, 0.55), CFrame.new(0, h / 2 + 0.1, 0) },
	}) do
		local edge = Scenery.block(parent, boardAt, borde[1], rgb(126, 92, 62), 0, Enum.Material.Wood)
		edge.Name = "SignEdge"
		edge.CastShadow = false
		edge.CanCollide = false
		edge.CFrame = board.CFrame * borde[2]
	end

	local gui = Instance.new("SurfaceGui")
	gui.Name = "Sign"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 50
	gui.MaxDistance = 260
	gui.Parent = board

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(1, -10, subtext and 0.58 or 1, 0)
	title.Position = UDim2.new(0, 5, 0, 0)
	title.Font = Enum.Font.FredokaOne
	title.TextScaled = true
	title.TextColor3 = rgb(74, 52, 36)
	title.Text = text
	title.Name = "Title"
	title.Parent = gui

	if subtext then
		local sub = Instance.new("TextLabel")
		sub.BackgroundTransparency = 1
		sub.Size = UDim2.new(1, -10, 0.34, 0)
		sub.Position = UDim2.new(0, 5, 0.6, 0)
		sub.Font = Enum.Font.GothamBold
		sub.TextScaled = true
		sub.TextColor3 = rgb(142, 112, 80)
		sub.Text = subtext
		sub.Name = "Sub"
		sub.Parent = gui
	end
	return gui
end

-- Un ancla invisible con nombre, para que el cliente ponga algo encima.
local function anchor(model, name, position)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.Transparency = 1
	part.Size = Vector3.new(1, 1, 1)
	part.CFrame = CFrame.new(position)
	part.Parent = model
	return part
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

----------------------------------------------------------------------
-- Islas, pasarelas y lineas
----------------------------------------------------------------------

local U = Lobby.U

local function trigger(part, kind, id, reach, extra)
	part:SetAttribute("Trigger", kind)
	part:SetAttribute("TriggerId", id)
	part:SetAttribute("Reach", reach)
	for k, v in pairs(extra or {}) do
		part:SetAttribute(k, v)
	end
	return part
end

--[[
	Una PARCELA: el suelo de una sala, a ras del cesped (no flota): una losa
	lisa de un color con una cenefa del color de acento alrededor.

	Antes cada sala era una isla flotante con su tapa de baldosas en
	ajedrez, su cuerpo y su raiz: decenas de partes por sala y cada una de
	un color sin relacion con las demas. Eso era lo que hacia que la plaza
	se viera desordenada y pesada. Ahora son cinco partes por sala.

	`_top2` ya no se usa (queda para no cambiar la firma).
]]
local PLOT_EDGE = 1.2
local function island(model, name, rect, top1, _top2, side)
	local group = Instance.new("Model")
	group.Name = name
	group.Parent = model
	local x0, y0, x1, y1 = rect[1], rect[2], rect[3], rect[4]
	local w, d = (x1 - x0) * U, (y1 - y0) * U
	local center = Lobby.at((x0 + x1) / 2, (y0 + y1) / 2)
	-- La losa: su cara de arriba en y = 0, enterrada en el cesped (que esta
	-- en -0.25), asi que asoma un escalon minimo.
	local floor = Scenery.block(group, center - Vector3.new(0, 0.35, 0), Vector3.new(w - 0.2, 0.7, d - 0.2), top1)
	floor.Name = "Floor"
	floor.CanCollide = true
	-- La cenefa, un pelo por encima y un pelo por fuera (sin caras que
	-- peleen entre si).
	local edges = {
		{ Vector3.new(w, 0.76, PLOT_EDGE), Vector3.new(0, 0, (d - PLOT_EDGE) / 2) },
		{ Vector3.new(w, 0.76, PLOT_EDGE), Vector3.new(0, 0, -(d - PLOT_EDGE) / 2) },
		{ Vector3.new(PLOT_EDGE, 0.76, d - PLOT_EDGE * 2), Vector3.new((w - PLOT_EDGE) / 2, 0, 0) },
		{ Vector3.new(PLOT_EDGE, 0.76, d - PLOT_EDGE * 2), Vector3.new(-(w - PLOT_EDGE) / 2, 0, 0) },
	}
	for _, e in ipairs(edges) do
		local edge = Scenery.block(group, center + e[2] - Vector3.new(0, 0.34, 0), e[1], side)
		edge.Name = "Edge"
		edge.CastShadow = false
		edge.CanCollide = true
	end
	return group, center
end

-- Una pasarela recta de un rectangulo de la rejilla, metida media celda
-- en las islas de cada punta para que no quede rendija.
local function straightWalk(model, rect)
	local x0, y0, x1, y1 = rect[1], rect[2], rect[3], rect[4]
	if x1 - x0 > y1 - y0 then
		local y = (y0 + y1) / 2
		return walkway(model, Lobby.at(x0 - 0.5, y), Lobby.at(x1 + 0.5, y), (y1 - y0) * U)
	end
	local x = (x0 + x1) / 2
	return walkway(model, Lobby.at(x, y0 - 0.5), Lobby.at(x, y1 + 0.5), (x1 - x0) * U)
end

--[[
	Una linea del juego en zigzag de a hacia b, dentro de una pasarela:
	tramos a lo largo y pasitos de lado, con la regla de esquina de
	siempre. Es la linea que une el hub.
]]
local LINE_WIDTH = 1.5
local LINE_HEIGHT = 0.36

local function zigzag(model, a, b, color, seed)
	local rng = Random.new(seed)
	local toward = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	local total = toward.Magnitude
	toward = toward.Unit
	local side = Vector3.new(-toward.Z, 0, toward.X)
	local y = Lobby.ORIGIN.Y + LINE_HEIGHT / 2 + 0.02
	local pos = Vector3.new(a.X, y, a.Z)
	local done = 0
	local sign = rng:NextNumber() < 0.5 and 1 or -1
	local offset = 0
	local half = LINE_WIDTH / 2
	local function segment(dir, length)
		local mid = pos + dir * (length / 2)
		local part = bar(model, "Line", mid, dir, length + LINE_WIDTH, LINE_WIDTH, LINE_HEIGHT, color)
		part.CastShadow = false
		pos += dir * length
	end
	while done < total - 1 do
		local step = math.min(rng:NextNumber(5, 8), total - done)
		segment(toward, step)
		done += step
		if done < total - 3 then
			local side_step = rng:NextNumber(1.6, 2.6)
			if math.abs(offset + sign * side_step) > U * 0.6 then
				sign = -sign
			end
			segment(side * sign, side_step)
			offset += sign * side_step
			sign = -sign
		end
	end
	local head = Scenery.block(model, pos + toward * half, Vector3.new(LINE_WIDTH, LINE_HEIGHT, LINE_WIDTH), color)
	head.CastShadow = false
end

----------------------------------------------------------------------
-- Salas
----------------------------------------------------------------------

-- Un arco (pilares, chaflanes, dintel) y su umbral de luz, mirando a
-- `inward`. Devuelve el dintel.
local function arch(group, at, inward, color, glow, gap, height)
	local sideways = Vector3.new(-inward.Z, 0, inward.X)
	local w = 1.8
	for _, k in ipairs({ -1, 1 }) do
		local foot = Scenery.block(group, at + sideways * (k * gap) + Vector3.new(0, 0.5, 0), Vector3.new(w + 1.2, 1, w + 1.2), color)
		foot.CFrame = CFrame.lookAt(foot.CFrame.Position, foot.CFrame.Position + inward)
		local p = Scenery.block(group, at + sideways * (k * gap) + Vector3.new(0, height / 2, 0), Vector3.new(w, height, w), color)
		p.CFrame = CFrame.lookAt(p.CFrame.Position, p.CFrame.Position + inward)
		p.CanCollide = true
		local c = Scenery.block(group, at, Vector3.new(w, 3.6, w), color)
		c.CFrame = CFrame.lookAt(at, at + inward) * CFrame.new(k * (gap - 1.2), height + 1.2, 0) * CFrame.Angles(0, 0, math.rad(k * 45))
	end
	local lintel = Scenery.block(group, at + Vector3.new(0, height + 2.4, 0), Vector3.new(gap * 2 - 2.4, w, w), color)
	lintel.CFrame = CFrame.lookAt(lintel.CFrame.Position, lintel.CFrame.Position + inward) * CFrame.Angles(0, math.rad(90), 0)
	local gate = Scenery.block(group, at + Vector3.new(0, (height + 2.4) / 2, 0), Vector3.new(gap * 2 - w, height + 1.6, 0.4), glow, 0, Enum.Material.Neon)
	gate.Name = "Gate"
	gate.CFrame = CFrame.lookAt(gate.CFrame.Position, gate.CFrame.Position + inward)
	gate.Transparency = 0.35
	gate.CastShadow = false
	return lintel
end

-- Un tablero oscuro con marco de neon; el cliente escribe en su cara.
local function board(group, name, at, facing, width, height)
	local b = Scenery.block(group, at, Vector3.new(width, height, 0.5), SIGN_BG)
	b.Name = name
	b.CFrame = CFrame.lookAt(at, at + facing) * CFrame.Angles(math.rad(-6), 0, 0)
	b.CanCollide = true
	local frame = Scenery.block(group, at, Vector3.new(width + 0.5, height + 0.5, 0.35), SIGN_STROKE, 0, Enum.Material.Neon)
	frame.CFrame = b.CFrame * CFrame.new(0, 0, 0.12)
	frame.Transparency = 0.25
	frame.CastShadow = false
	Scenery.block(group, at - Vector3.new(0, height / 2 + 1.6, 0), Vector3.new(0.7, 3.4, 0.7), SIGN_BG)
	return b
end

--[[
	Sala de mundo: isla del suelo del mundo, arco de entrada mirando a la
	plaza (por donde llega su pasarela), un pedestal por nivel con su
	maqueta encima y un circulo delante para jugarlo, y el tablero de
	records del mundo. Alrededor, el paisaje de ese mundo.
]]
local function worldRoom(model, room, index)
	local theme = Config.themes[room.id]
	local white = Color3.new(1, 1, 1)
	local group, center = island(model, "Room_" .. room.id, room.rect,
		theme.ground:Lerp(white, 0.22), theme.ground:Lerp(white, 0.12), theme.edge)
	group:SetAttribute("World", room.id)
	local _, toward = Lobby.roomFrame(room)
	local sideways = Vector3.new(-toward.Z, 0, toward.X)

	-- El arco, en la esquina que mira a la plaza.
	local archAt = center + toward * (5.6 * U)
	local lintel = arch(group, archAt, toward, theme.trail, theme.fog, 5.6, 14)
	anchor(group, "PortalGem", lintel.CFrame.Position + Vector3.new(0, 3.8, 0))
	local levels = Lobby.levelsOf(room.id)
	local count = #levels
	-- El del arco va colgado encima del dintel, mirando a quien llega por
	-- la pasarela (`toward` apunta a la plaza).
	sign(lintel, worldLabel(room.id), count == 0 and "próximamente" or (count == 1 and "1 nivel" or count .. " niveles"), Vector3.new(0, 5.5, 0), toward, true)

	-- Pedestales.
	local spots = Lobby.pedestalSpots(room)
	for i, spot in ipairs(spots) do
		local levelId = levels[i]
		local base = CFrame.lookAt(spot.at, spot.at + spot.inward)
		local body = Scenery.block(group, spot.at + Vector3.new(0, 1.4, 0), Vector3.new(7, 2.8, 7), levelId and theme.trail or Scenery.tint(theme.edge, 0.1))
		body.CFrame = base + Vector3.new(0, 1.4, 0)
		body.CanCollide = true
		local top = Scenery.block(group, spot.at, Vector3.new(6, 0.5, 6), theme.ground:Lerp(white, 0.3))
		top.Name = "PedestalTop"
		top.CFrame = base + Vector3.new(0, 3.05, 0)
		top.CanCollide = true
		top:SetAttribute("Slot", i)
		if levelId then
			top:SetAttribute("LevelId", levelId)
			-- La maqueta: un tramo del camino con la linea en zigzag.
			local pts = { Vector3.new(-2.2, 0, 1.4), Vector3.new(-0.6, 0, 1.4), Vector3.new(-0.6, 0, -0.2), Vector3.new(1, 0, -0.2), Vector3.new(1, 0, -1.8) }
			for k = 1, #pts - 1 do
				local a = (base * CFrame.new(pts[k])).Position + Vector3.new(0, 3.45, 0)
				local b = (base * CFrame.new(pts[k + 1])).Position + Vector3.new(0, 3.45, 0)
				local dir = (b - a).Unit
				local road = bar(group, "Road", (a + b) / 2, dir, (b - a).Magnitude + 1.3, 1.3, 0.25, Lobby.theme.path)
				road.CastShadow = false
				local line = bar(group, "Line", (a + b) / 2 + Vector3.new(0, 0.2, 0), dir, (b - a).Magnitude + 0.5, 0.5, 0.2, theme.trail)
				line.CastShadow = false
			end
			-- El circulo para jugarlo.
			local pad = disc(group, "PlayPad", spot.pad + Vector3.new(0, 0.08, 0), 6, 0.16, white, Enum.Material.SmoothPlastic, false)
			disc(group, "PadRing", spot.pad + Vector3.new(0, 0.06, 0), 6.8, 0.12, theme.trail, Enum.Material.Neon, false)
			trigger(pad, "level", "level:" .. levelId, 3.4, { World = room.id, LevelId = levelId })
		end
	end

	-- El tablero de records del mundo, junto al arco, mirando adentro.
	board(group, "Board", archAt - toward * (1.4 * U) + sideways * (2.2 * U) + Vector3.new(0, 4.4, 0), -toward, 7, 5)

	--[[
		El paisaje del mundo, ORDENADO y de SU mundo: en las cuatro esquinas
		de la parcela y a lo largo del borde del fondo, a distancias
		iguales, lejos del arco y de los pedestales. Cada mundo con lo suyo
		de la biblioteca Decor (robles y pinos en el bosque, arboles de
		cristal y setas que brillan en la noche, cristales en la cueva,
		cactus en el desierto). Antes eran 28 intentos al azar.
	]]
	local WORLD_DECOR = {
		bosque = { ids = { "roble", "arbol_cubos", "abedul" }, palette = "bosque" },
		noche = { ids = { "seta_gigante", "hongos_brillantes", "farol_noche" }, palette = "noche", glow = true },
		cueva = { ids = { "estalagmita", "hongos_brillantes" }, palette = "cueva", glow = true },
		desierto = { ids = { "saguaro", "cactus_bola", "nopal", "pilar_roca" }, palette = "desierto" },
	}
	local style = WORLD_DECOR[room.id] or WORLD_DECOR.bosque
	local r = room.rect
	local inset = 0.9
	local spotsDeco = {
		Lobby.at(r[1] + inset, r[2] + inset), Lobby.at(r[3] - inset, r[2] + inset),
		Lobby.at(r[1] + inset, r[4] - inset), Lobby.at(r[3] - inset, r[4] - inset),
	}
	-- El borde del fondo (el contrario a la plaza), repartido.
	local back = center - toward * (4.1 * U)
	for k = -2, 2 do
		table.insert(spotsDeco, back + sideways * (k * 1.8 * U))
	end
	local n = 0
	for _, p in ipairs(spotsDeco) do
		local free = (p - archAt).Magnitude > 2.4 * U
		for _, spot in ipairs(spots) do
			if (p - spot.at).Magnitude < 1.3 * U or (p - spot.pad).Magnitude < 1.1 * U then
				free = false
			end
		end
		if free then
			n += 1
			local id = style.ids[(n + index) % #style.ids + 1]
			decor(id, group, CFrame.new(p), { palette = style.palette, glow = style.glow, detail = 1, scale = 1.1 })
		end
	end
	return group
end

-- Isla de una sala que no es mundo, con su letrero.
local function plainRoom(model, room)
	local c = room.colors
	-- El suelo, claro y casi igual en todas (el color de la sala va en la
	-- cenefa y en lo que hay encima): asi el parque combina entero.
	local group, center = island(model, "Room_" .. room.id, room.rect, c[1]:Lerp(Color3.new(1, 1, 1), 0.6), c[2], c[3])
	local _, toward = Lobby.roomFrame(room)
	--[[
		El cartel de la sala se planta en la ORILLA por la que se entra (no
		en el centro de la isla, donde estorbaba y no se leia), mirando a la
		plaza. `toward` apunta de la sala hacia el centro.
	]]
	local entrada = center + toward * (Lobby.U * 3.2)
	sign(anchor(group, "RoomSign", entrada), room.label, room.sub, nil, toward)
	return group, center, toward
end

--[[
	LA TIENDA: una casita de dulces, del color de su isla (rosa y nata), con
	tejado a dos aguas, toldo de rayas con bolitas, escaparates en los
	lados y estanterias llenas de muestras de linea. Detras del mostrador
	atiende el tendero (el avatar del dueño, ver LobbyService). Acercarse
	al mostrador abre la tienda (ShopSpot). Delante, pedestales con una L
	de cada color, como un escaparate en la calle.

	Todo se mide en un marco propio: x a lo ancho, y hacia arriba y z hacia
	la plaza (la casa mira a la plaza).
]]
local SHOP_SAMPLES = { rgb(240, 82, 66), rgb(90, 200, 255), rgb(255, 200, 70), rgb(255, 74, 216) }
local SHELF_COLORS = {
	rgb(124, 207, 188), rgb(255, 150, 196), rgb(150, 215, 255), rgb(98, 80, 200), rgb(255, 196, 64),
	rgb(235, 60, 70), rgb(255, 74, 216), rgb(140, 255, 60), rgb(170, 110, 255), rgb(255, 110, 20),
}
local function shopRoom(model, room)
	local group, center, toward = plainRoom(model, room)
	local right = Vector3.yAxis:Cross(toward)
	local frame = CFrame.fromMatrix(center, right, Vector3.yAxis, toward)
	local cream = rgb(255, 246, 236)
	local wall = room.colors[2]
	local accent = room.colors[3]
	local white = rgb(255, 255, 255)
	local hot = rgb(255, 110, 150)

	local function box(name, size, x, y, z, color, material, collide)
		local part = Scenery.block(group, center, size, color, 0, material)
		part.Name = name
		part.CFrame = frame * CFrame.new(x, y, z)
		part.CanCollide = collide == true
		return part
	end

	-- El suelo de la casa, las paredes y los escaparates.
	box("ShopDeck", Vector3.new(30, 0.4, 20), 0, 0.2, -4, cream, nil, true)
	box("ShopWall", Vector3.new(30, 12, 1), 0, 6.4, -13.5, wall, nil, true)
	box("ShopWainscot", Vector3.new(30.2, 2.4, 1.2), 0, 1.6, -13.5, accent)
	for _, side in ipairs({ -1, 1 }) do
		box("ShopWall", Vector3.new(1, 12, 14), side * 14.5, 6.4, -7, wall, nil, true)
		box("ShopWainscot", Vector3.new(1.2, 2.4, 14.2), side * 14.5, 1.6, -7, accent)
		local glass = box("ShopWindow", Vector3.new(1.15, 3.6, 5.2), side * 14.5, 7, -7, rgb(190, 235, 255), Enum.Material.Glass)
		glass.Transparency = 0.45
		box("ShopWindowFrame", Vector3.new(1.25, 0.35, 5.8), side * 14.5, 8.95, -7, white)
		box("ShopWindowFrame", Vector3.new(1.25, 0.35, 5.8), side * 14.5, 5.05, -7, white)
		-- Postes de la esquina de delante.
		box("ShopPost", Vector3.new(1.2, 10.4, 1.2), side * 14.4, 5.6, 0, white, nil, true)
	end

	-- El letrero de la fachada: una viga blanca con TIENDA en grande.
	local header = box("ShopHeader", Vector3.new(30, 2.6, 1), 0, 11.7, 0.2, white)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "ShopTitle"
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.MaxDistance = 300
	gui.Parent = header
	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Size = UDim2.fromScale(1, 1)
	title.Font = Enum.Font.FredokaOne
	title.TextScaled = true
	title.TextColor3 = accent
	title.Text = "♪  TIENDA  ♪"
	title.Parent = gui

	-- Tejado a dos aguas, con la cumbrera blanca.
	prism(group, accent, frame * CFrame.new(0, 13, -6.5), 32, 6, 17)
	box("ShopRidge", Vector3.new(32.4, 0.6, 0.8), 0, 19, -6.5, white)

	-- Toldo de rayas, inclinado hacia la plaza, con bolitas en el borde.
	local tilt = math.rad(22)
	for i = 0, 13 do
		local x = -13 + i * 2
		local color = i % 2 == 0 and white or hot
		local stripe = box("ShopAwning", Vector3.new(2, 0.25, 4.5), x, 9.6, 2.2, color)
		stripe.CFrame = frame * CFrame.new(x, 9.6, 2.2) * CFrame.Angles(tilt, 0, 0)
		local ball = Instance.new("Part")
		ball.Name = "ShopAwningBall"
		ball.Shape = Enum.PartType.Ball
		ball.Anchored = true
		ball.CanCollide = false
		ball.Material = Enum.Material.SmoothPlastic
		ball.Color = color
		ball.Size = Vector3.new(0.9, 0.9, 0.9)
		ball.CFrame = frame * CFrame.new(x, 9.6 - 2.25 * math.sin(tilt) - 0.35, 2.2 + 2.25 * math.cos(tilt))
		ball.Parent = group
	end

	-- El mostrador, con su caja registradora.
	box("ShopCounter", Vector3.new(20, 3.4, 2.6), 0, 2.1, -1.5, rgb(255, 232, 240), nil, true)
	box("ShopCounterTop", Vector3.new(21, 0.4, 3.2), 0, 3.95, -1.5, accent)
	for k = -4, 4 do
		box("ShopCounterStripe", Vector3.new(0.5, 3.4, 0.1), k * 2.2, 2.1, -0.15, white)
	end
	box("ShopRegister", Vector3.new(1.8, 1.2, 1.4), 6.5, 4.75, -1.8, rgb(52, 56, 74))
	box("ShopRegisterScreen", Vector3.new(1.4, 0.6, 0.1), 6.5, 5.6, -1.45, rgb(110, 232, 255), Enum.Material.Neon).CastShadow = false

	-- Estanterias en la pared del fondo, llenas de muestras.
	local n = 0
	for row, y in ipairs({ 4.2, 6.9, 9.6 }) do
		box("ShopShelf", Vector3.new(26, 0.35, 1.8), 0, y, -12.4, white)
		for k = -2, 2 do
			n += 1
			local color = SHELF_COLORS[(n - 1) % #SHELF_COLORS + 1]
			local x = k * 5 + (row % 2 == 0 and 1.2 or 0)
			-- Una L de linea, como las de la tienda.
			box("ShelfSample", Vector3.new(2.2, 0.7, 0.7), x - 0.4, y + 0.55, -12.4, color, Enum.Material.Neon).CastShadow = false
			box("ShelfSample", Vector3.new(0.7, 0.7, 1.5), x + 0.75, y + 0.55, -12.0, color, Enum.Material.Neon).CastShadow = false
		end
	end

	-- El sitio del tendero: detras del mostrador, mirando a la plaza.
	local keeperAt = (frame * CFrame.new(0, 0.4, -5)).Position
	local keeper = anchor(group, "ShopKeeperSpot", keeperAt)
	keeper.CFrame = CFrame.lookAt(keeperAt, keeperAt + toward)

	-- Farolillos a los lados de la entrada.
	for _, side in ipairs({ -1, 1 }) do
		box("ShopLampPost", Vector3.new(0.5, 7, 0.5), side * 17.5, 3.5, 3, rgb(126, 92, 62), Enum.Material.Wood)
		local lamp = box("ShopLamp", Vector3.new(1.5, 1.5, 1.5), side * 17.5, 7.4, 3, rgb(255, 226, 170), Enum.Material.Neon)
		lamp.Shape = Enum.PartType.Ball
		lamp.CastShadow = false
		local light = Instance.new("PointLight")
		light.Color = rgb(255, 214, 160)
		light.Range = 16
		light.Brightness = 1.2
		light.Parent = lamp
	end

	-- La alfombra de la entrada.
	box("ShopRug", Vector3.new(12, 0.12, 4.5), 0, 0.08, 8.2, accent).CastShadow = false

	-- Escaparate en la calle: pedestales con una L de cada color.
	for i, color in ipairs(SHOP_SAMPLES) do
		local x = ({ -24, -16, 16, 24 })[i]
		local at = (frame * CFrame.new(x, 0, 12)).Position
		local base = CFrame.lookAt(at, at + toward)
		local stand = Scenery.block(group, at, Vector3.new(4.5, 3, 4.5), Lobby.theme.path)
		stand.CFrame = base + Vector3.new(0, 1.5, 0)
		stand.CanCollide = true
		local pa = (base * CFrame.new(-1.4, 0, 1)).Position + Vector3.new(0, 3.3, 0)
		local pb = (base * CFrame.new(0.4, 0, 1)).Position + Vector3.new(0, 3.3, 0)
		local pc = (base * CFrame.new(0.4, 0, -1.2)).Position + Vector3.new(0, 3.3, 0)
		for _, seg in ipairs({ { pa, pb }, { pb, pc } }) do
			local dir = (seg[2] - seg[1]).Unit
			local part = bar(group, "Sample", (seg[1] + seg[2]) / 2, dir, (seg[2] - seg[1]).Magnitude + 0.8, 0.8, 0.6, color, Enum.Material.Neon)
			part.CastShadow = false
		end
	end

	-- Acercarse al mostrador abre la tienda.
	local spot = anchor(group, "ShopSpot", (frame * CFrame.new(0, 0, 4.5)).Position)
	trigger(spot, "shop", "shop", 5)
end

-- Pista de baile (baldosas que el cliente enciende al ritmo), cabina de DJ
-- y piano. Delante de la cabina se abren las canciones.
local function musicRoom(model, room)
	local group, center, toward = plainRoom(model, room)
	local sideways = Vector3.new(-toward.Z, 0, toward.X)
	local r = room.rect
	for gx = r[1] + 1, r[3] - 3 do
		for gy = r[2] + 1, r[4] - 2 do
			local tile = Scenery.block(group, Lobby.at(gx + 0.5, gy + 0.5, 0.06), Vector3.new(U - 0.3, 0.12, U - 0.3), Lobby.theme.path)
			tile.Name = "DanceTile"
			tile.CastShadow = false
			tile:SetAttribute("I", gx)
			tile:SetAttribute("J", gy)
		end
	end
	local boothAt = center - toward * (2.6 * U)
	djBooth(group, boothAt, toward)
	piano(group, center + sideways * (3.6 * U) - toward * (0.4 * U), sideways * -1, 12)
	local spot = anchor(group, "MusicSpot", boothAt + toward * 7)
	trigger(spot, "music", "music", 6.5)
	-- Una bola de disco sobre la pista y un ecualizador que brilla detras
	-- de la cabina (Decor).
	local floorCenter = Lobby.at((r[1] + 1 + r[3] - 2) / 2, (r[2] + 1 + r[4] - 1) / 2)
	decor("bola_disco", group, CFrame.new(floorCenter), { glow = true })
	local eqAt = boothAt - toward * 4.5
	decor("ecualizador", group, CFrame.lookAt(eqAt, eqAt + toward), { glow = true, yaw = 0, scale = 1.4 })
end

-- Desafio diario: un arco dorado. Por ahora avisa que llega pronto.
local function dailyRoom(model, room)
	local group, center, toward = plainRoom(model, room)
	arch(group, center, toward, rgb(255, 200, 70), rgb(255, 244, 200), 5, 12)
	local spot = anchor(group, "DailySpot", center)
	trigger(spot, "daily", "daily", 4.6)
end

-- Taller: la mesa de dibujo del editor, con un nivel dibujado en lineas
-- de colores, y cubos apilados.
local function workshopRoom(model, room)
	local group, center, toward = plainRoom(model, room)
	local sideways = Vector3.new(-toward.Z, 0, toward.X)
	local boardAt = center - toward * 3 + Vector3.new(0, 4.6, 0)
	local base = CFrame.lookAt(boardAt, boardAt + toward) * CFrame.Angles(math.rad(-14), 0, 0)
	local desk = Scenery.block(group, boardAt, Vector3.new(12, 7, 0.6), Lobby.theme.path)
	desk.CFrame = base
	desk.CanCollide = true
	local frame = Scenery.block(group, boardAt, Vector3.new(12.6, 7.6, 0.4), room.colors[3])
	frame.CFrame = base * CFrame.new(0, 0, 0.14)
	local rng = Random.new(17)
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
	local height = 0
	for _, s in ipairs({ 3, 2.2, 1.5 }) do
		local cube = Scenery.block(group, center + sideways * 9 + Vector3.new(0, height + s / 2, 0), Vector3.new(s, s, s), room.colors[3], rng:NextNumber(0, 45))
		cube.CanCollide = true
		height += s
	end
	local spot = anchor(group, "WorkshopSpot", center + toward * 2 + Vector3.new(0, 0, 0))
	trigger(spot, "community", "community", 4.2)
end

-- Salon de la fama: podio de tres alturas y el tablero de records de
-- todos los niveles, de pie detras, mirando a la plaza.
local function fameRoom(model, room)
	local group, center, toward = plainRoom(model, room)
	local sideways = Vector3.new(-toward.Z, 0, toward.X)
	local podium = { { 0, 4, rgb(255, 200, 70) }, { -1, 2.8, rgb(217, 221, 232) }, { 1, 2, rgb(232, 168, 106) } }
	for i, p in ipairs(podium) do
		local at = center + sideways * (p[1] * 7) - toward * 2
		local step = Scenery.block(group, at + Vector3.new(0, p[2] / 2, 0), Vector3.new(6.6, p[2], 6.6), p[3])
		step.CFrame = CFrame.lookAt(step.CFrame.Position, step.CFrame.Position + toward)
		step.CanCollide = true
		anchor(group, "Podium" .. i, at + Vector3.new(0, p[2], 0))
	end
	local boardAt = center - toward * (2.6 * U) + Vector3.new(0, 7.2, 0)
	local records = Scenery.block(model, boardAt, Vector3.new(13, 8, 0.6), SIGN_BG)
	records.Name = "RecordsBoard"
	records.CFrame = CFrame.lookAt(boardAt, boardAt + toward)
	records.CanCollide = true
	local frame = Scenery.block(model, boardAt, Vector3.new(13.6, 8.6, 0.4), SIGN_STROKE, 0, Enum.Material.Neon)
	frame.Name = "RecordsFrame"
	frame.CFrame = records.CFrame * CFrame.new(0, 0, 0.12)
	frame.Transparency = 0.3
	frame.CastShadow = false
	Scenery.block(group, boardAt - Vector3.new(0, 5.6, 0), Vector3.new(1.2, 3.4, 1.2), SIGN_BG).CanCollide = true
	anchor(model, "GemAnchor", boardAt + Vector3.new(0, 7, 0))
end

--[[
	La plaza: el tocadiscos gigante (aparicion) con su etiqueta roja, los
	surcos y el eje; un anillo de baldosas de colores que laten; y el
	cofre diario. El disco se pisa (un escalon de medio stud); lo que gira
	son piezas finas encima, en el cliente.
]]
Lobby.DISC_RADIUS = 26
Lobby.BEAT_RADIUS = 4.75 * Lobby.U
local function plaza(model)
	local white = Color3.new(1, 1, 1)
	local group, center = island(model, "Plaza", Lobby.room("plaza").rect, rgb(251, 248, 242), rgb(241, 236, 227), Lobby.theme.edge)
	local vinyl = disc(group, "Vinyl", center + Vector3.new(0, 0.25, 0), Lobby.DISC_RADIUS * 2, 0.5, rgb(42, 40, 56))
	vinyl.CanCollide = true
	for _, k in ipairs({ 0.9, 0.76, 0.62, 0.48 }) do
		local groove = disc(group, "Groove", center + Vector3.new(0, 0.51, 0), Lobby.DISC_RADIUS * 2 * k, 0.02, rgb(74, 70, 100), nil, false)
		groove.CastShadow = false
		local inner = disc(group, "Groove", center + Vector3.new(0, 0.52, 0), Lobby.DISC_RADIUS * 2 * k - 0.5, 0.02, rgb(42, 40, 56), nil, false)
		inner.CastShadow = false
	end
	local label = disc(group, "Label", center + Vector3.new(0, 0.54, 0), 16, 0.04, rgb(240, 82, 66), nil, false)
	label.CastShadow = false
	--[[
		"Empieza aqui": el tutorial, en el centro del disco, delante de
		donde aparece todo el que entra. Pedestal con su maqueta y el
		circulo para jugarlo, como en las salas de mundo. Sin tutorial,
		el eje del disco.
	]]
	local tutorial = Lobby.levelsOf("tutorial")[1]
	if tutorial then
		group:SetAttribute("World", "tutorial")
		local base = CFrame.lookAt(center, center + Vector3.new(0, 0, 1))
		local body = Scenery.block(group, center, Vector3.new(7, 2.8, 7), rgb(240, 82, 66))
		body.CFrame = base + Vector3.new(0, 0.5 + 1.4, 0)
		body.CanCollide = true
		local top = Scenery.block(group, center, Vector3.new(6, 0.5, 6), white)
		top.Name = "PedestalTop"
		top.CFrame = base + Vector3.new(0, 0.5 + 3.05, 0)
		top.CanCollide = true
		top:SetAttribute("LevelId", tutorial)
		top:SetAttribute("Slot", 1)
		local pts = { Vector3.new(-2.2, 0, 1.4), Vector3.new(-0.6, 0, 1.4), Vector3.new(-0.6, 0, -0.2), Vector3.new(1, 0, -0.2), Vector3.new(1, 0, -1.8) }
		for k = 1, #pts - 1 do
			local a = (base * CFrame.new(pts[k])).Position + Vector3.new(0, 3.95, 0)
			local b = (base * CFrame.new(pts[k + 1])).Position + Vector3.new(0, 3.95, 0)
			local dir = (b - a).Unit
			bar(group, "Road", (a + b) / 2, dir, (b - a).Magnitude + 1.3, 1.3, 0.25, rgb(226, 230, 246)).CastShadow = false
			bar(group, "Line", (a + b) / 2 + Vector3.new(0, 0.2, 0), dir, (b - a).Magnitude + 0.5, 0.5, 0.2, rgb(240, 82, 66)).CastShadow = false
		end
		local padAt = center + Vector3.new(0, 0.5, 1.6 * U)
		local pad = disc(group, "PlayPad", padAt + Vector3.new(0, 0.08, 0), 6, 0.16, white, Enum.Material.SmoothPlastic, false)
		disc(group, "PadRing", padAt + Vector3.new(0, 0.06, 0), 6.8, 0.12, rgb(255, 200, 70), Enum.Material.Neon, false)
		trigger(pad, "level", "level:" .. tutorial, 3.4, { World = "tutorial", LevelId = tutorial })
		-- Junto al circulo de jugar, mirando a quien se acerca desde la plaza.
		sign(anchor(group, "TutorialSign", padAt + Vector3.new(0, 0.2, 2.6)), "Empieza aquí", "tutorial", nil, Vector3.new(0, 0, 1))
	else
		disc(group, "Spindle", center + Vector3.new(0, 0.9, 0), 1.6, 0.8, white, nil, false)
	end
	-- Dos franjas de brillo sobre la etiqueta: son las que giran (cliente).
	for k = 0, 1 do
		local shine = Scenery.block(group, center + Vector3.new(0, 0.58, 0), Vector3.new(14, 0.02, 1.2), rgb(255, 150, 140))
		shine.Name = "Spin"
		shine.CastShadow = false
		shine.CFrame = CFrame.new(center + Vector3.new(0, 0.58, 0)) * CFrame.Angles(0, k * math.pi / 2, 0)
	end
	for i = 1, 20 do
		local a = (i - 1) / 20 * math.pi * 2
		local at = center + Vector3.new(math.cos(a), 0, math.sin(a)) * Lobby.BEAT_RADIUS + Vector3.new(0, 0.05, 0)
		local tile = disc(group, "BeatTile", at, 3.2, 0.1, BEAT_COLORS[(i - 1) % 4 + 1], Enum.Material.Neon, false)
		tile.CastShadow = false
		tile:SetAttribute("Index", i)
	end
	-- Cofre diario (por ahora decorado).
	local chestAt = Lobby.at(24.3, 15.6)
	Scenery.block(group, chestAt + Vector3.new(0, 1.2, 0), Vector3.new(4.2, 2.4, 3), rgb(255, 233, 168)).CanCollide = true
	Scenery.block(group, chestAt + Vector3.new(0, 2.9, 0), Vector3.new(4.4, 1.1, 3.2), rgb(255, 200, 70))
	Scenery.block(group, chestAt + Vector3.new(0, 1.9, -1.55), Vector3.new(0.9, 1.1, 0.2), rgb(227, 154, 18))
	local spot = anchor(group, "ChestSpot", chestAt + Vector3.new(0, 0, 3.5))
	trigger(spot, "chest", "chest", 3.6)

	--[[
		LOS SETOS: un marco verde con flores alrededor de la plaza, por
		fuera, con un hueco en cada calle. Es lo que hace que la plaza se
		lea como plaza (un sitio con borde) y no como un suelo mas. Van en
		tramos largos (seto de Decor, con el largo del tramo) y se chocan
		con ellos: no se atraviesan.
	]]
	local r = Lobby.room("plaza").rect
	local out = 0.75 -- celdas por fuera del borde
	local function onRoad(gx, gy)
		for _, w in ipairs(Lobby.WALKS) do
			if gx > w[1] - 0.6 and gx < w[3] + 0.6 and gy > w[2] - 0.6 and gy < w[4] + 0.6 then
				return true
			end
		end
		-- Las diagonales salen por las esquinas.
		return math.abs(math.abs(gx - 20) - math.abs(gy - 20)) < 2.2
	end
	local function hedgeRun(fx, fy, tx, ty)
		local a, b = Lobby.at(fx, fy), Lobby.at(tx, ty)
		local length = (b - a).Magnitude
		if length < 3 then
			return
		end
		local hedge = decor("seto", group, CFrame.fromMatrix((a + b) / 2, (b - a).Unit, Vector3.yAxis),
			{ length = length, flowers = true, palette = "bosque", yaw = 0 })
		hedge.Name = "Hedge"
		for _, part in ipairs(hedge:GetDescendants()) do
			if part:IsA("BasePart") and part.Size.Y > 1 then
				part.CanCollide = true
			end
		end
	end
	local sides = {
		{ function(t) return t, r[2] - out end, r[1] - out, r[3] + out },
		{ function(t) return t, r[4] + out end, r[1] - out, r[3] + out },
		{ function(t) return r[1] - out, t end, r[2] - out, r[4] + out },
		{ function(t) return r[3] + out, t end, r[2] - out, r[4] + out },
	}
	for _, side in ipairs(sides) do
		local point, t0, t1 = side[1], side[2], side[3]
		local runStart = nil
		local step = 0.25
		local t = t0
		while t <= t1 + 1e-6 do
			local gx, gy = point(t)
			local blocked = onRoad(gx, gy)
			if not blocked and not runStart then
				runStart = t
			elseif blocked and runStart then
				local ax, ay = point(runStart)
				local bx, by = point(t - step)
				hedgeRun(ax, ay, bx, by)
				runStart = nil
			end
			t += step
		end
		if runStart then
			local ax, ay = point(runStart)
			local bx, by = point(t1)
			hedgeRun(ax, ay, bx, by)
		end
	end
	return center
end

--[[
	Una montana lejana: un prisma triangular palido, que la niebla
	desdibuja. `distance` y `drop` permiten varias filas a distintas
	profundidades, y `tint` cambia su color (verdes cerca, azuladas al
	fondo), que es lo que da sensacion de valle y no de telon pintado.
]]
local function mountain(model, angle, height, width, rng, distance, drop, tint)
	local a = math.rad(angle)
	local dir = Vector3.new(math.cos(a), 0, math.sin(a))
	local center = Lobby.ORIGIN + dir * (distance or Lobby.MOUNTAIN_DISTANCE) - Vector3.new(0, drop or 20, 0)
	local base = tint or rgb(196, 200, 232)
	local color = base:Lerp(Lobby.theme.fog, rng:NextNumber(0.1, 0.35))
	prism(model, color, CFrame.lookAt(center, center + dir), width * 1.4, height, width)
end

----------------------------------------------------------------------
-- El hub
----------------------------------------------------------------------

function Lobby.build(parent)
	local model = Instance.new("Model")
	model.Name = "Lobby"

	plaza(model)
	for i, room in ipairs(Lobby.ROOMS) do
		if room.kind == "world" then
			worldRoom(model, room, i)
		elseif room.kind == "shop" then
			shopRoom(model, room)
		elseif room.kind == "music" then
			musicRoom(model, room)
		elseif room.kind == "daily" then
			dailyRoom(model, room)
		elseif room.kind == "community" then
			workshopRoom(model, room)
		elseif room.kind == "fame" then
			fameRoom(model, room)
		end
	end

	local walks = Instance.new("Model")
	walks.Name = "Walks"
	walks.Parent = model
	for _, rect in ipairs(Lobby.WALKS) do
		straightWalk(walks, rect)
	end
	for i, world in ipairs(Lobby.WORLDS) do
		local d = Lobby.DIAGONALS[world.id]
		local a, b = Lobby.at(d[1][1], d[1][2]), Lobby.at(d[2][1], d[2][2])
		local dir = (b - a).Unit
		-- Se mete una celda y media en cada isla: llega hasta el arco.
		walkway(walks, a - dir * (1.5 * U), b + dir * (1.5 * U), Lobby.WALK_WIDTH * U)
		zigzag(walks, a - dir * (1.2 * U), b + dir * (1.2 * U), Config.themes[world.id].trail, i * 131)
	end

	local rng = Random.new(2024)
	--[[
		El horizonte: tres filas de montanas en vez de una. Las de delante
		son verdes y bajas, las del medio medianas y las del fondo altas y
		azuladas. Asi el valle se ve profundo y la plaza queda rodeada, no
		recortada contra el cielo.
	]]
	local VERDE_CERCA = rgb(150, 206, 150)
	local VERDE_MEDIO = rgb(172, 202, 198)
	local AZUL_FONDO = rgb(186, 196, 232)
	-- Apoyadas EN el pasto (caida casi nula): con el parque al nivel de la
	-- plaza, hundirlas las dejaria asomando como dientes.
	for i = 0, 11 do
		local a = i * 30 + rng:NextNumber(-8, 8)
		mountain(model, a, rng:NextNumber(42, 70), rng:NextNumber(70, 110), rng, 400, 2, VERDE_CERCA)
	end
	for i = 0, 9 do
		local a = i * 36 + 18 + rng:NextNumber(-10, 10)
		mountain(model, a, rng:NextNumber(80, 120), rng:NextNumber(100, 160), rng, 520, 4, VERDE_MEDIO)
	end
	for i = 0, 7 do
		local a = i * 45 + rng:NextNumber(-12, 12)
		mountain(model, a, rng:NextNumber(150, 210), rng:NextNumber(150, 230), rng, 700, 6, AZUL_FONDO)
	end

	--[[
		El suelo de nubes. La plaza flota, pero debajo no puede haber un
		agujero negro: eso es lo que hacia que se sintiera un sitio de paso
		colgado en el vacio. Un manto ancho de nubes cierra la vista por
		abajo y convierte la caida en algo blando (ademas, LobbyService
		rescata a quien se cae, asi que nadie muere aqui).
	]]
	--[[
		El parque, AL MISMO NIVEL que las plataformas y pisable: se sale de
		la plaza caminando y se sigue por el pasto. Antes estaba 38 studs
		mas abajo y era solo decorado; asi el sitio se siente un lugar y no
		una maqueta colgada.

		La tapa queda un pelo por debajo de las islas (-0.25) para que sus
		baldosas se sigan leyendo por encima.
	]]
	do
		local GRASS_TOP = -0.25
		local thickness = 24
		local suelo = Lobby.ORIGIN + Vector3.new(0, GRASS_TOP - thickness / 2, 0)
		local pasto = disc(model, "ParkGround", suelo, 980, thickness, rgb(150, 206, 130), Enum.Material.Grass, true)
		pasto.CastShadow = false

		-- Lomas suaves: bajas (hasta 1.8) para poder subirlas andando, de
		-- verdes un poco distintos, que el pasto no sea una alfombra lisa.
		for _ = 1, 12 do
			local a = rng:NextNumber(0, math.pi * 2)
			local r = rng:NextNumber(150, 430)
			local alto = rng:NextNumber(0.8, 1.8)
			local at = Lobby.ORIGIN + Vector3.new(math.cos(a) * r, GRASS_TOP + alto - thickness / 2, math.sin(a) * r)
			local verde = rgb(150, 206, 130):Lerp(rgb(124, 190, 114), rng:NextNumber(0, 1))
			local loma = disc(model, "Hill", at, rng:NextNumber(70, 180), thickness, verde, Enum.Material.Grass, true)
			loma.CastShadow = false
		end

		-- Un lago, para que el parque tenga un sitio donde descansar la vista.
		local lagoAt = Lobby.ORIGIN + Vector3.new(210, GRASS_TOP - 0.6, -170)
		local lago = disc(model, "Pond", lagoAt, 150, 2, rgb(130, 206, 226), Enum.Material.Glass, false)
		lago.CastShadow = false
		lago.Transparency = 0.3

		--[[
			LA AVENIDA: una hilera de arboles alrededor de todo el pueblo, a
			distancias iguales: robles y, uno de cada tres, un cerezo rosa. Es el borde verde
			que cierra el parque y lo ordena.
		]]
		local AVENIDA = 188
		local count = 22
		for i = 1, count do
			local a = (i / count) * math.pi * 2
			local at = Lobby.ORIGIN + Vector3.new(math.cos(a) * AVENIDA, 0, math.sin(a) * AVENIDA)
			if (at - lagoAt).Magnitude > 92 then
				if i % 3 == 0 then
					decor("cerezo", model, CFrame.new(at), { palette = "sakura", detail = 1, scale = 1.4 })
				else
					decor("roble", model, CFrame.new(at), { palette = "bosque", detail = 1, scale = 1.4 })
				end
			end
		end
		-- Campo de fuera: pocas cosas, sueltas, lejos de la avenida.
		local colocados = 0
		local FIELD = { "roble", "abedul", "roble", "cerezo" }
		for _ = 1, 120 do
			if colocados >= 14 then
				break
			end
			local a = rng:NextNumber(0, math.pi * 2)
			local r = rng:NextNumber(230, 450)
			local at = Lobby.ORIGIN + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
			if (at - lagoAt).Magnitude > 95 then
				colocados += 1
				local id = FIELD[colocados % #FIELD + 1]
				decor(id, model, CFrame.new(at), { palette = id == "cerezo" and "sakura" or "bosque", detail = 1, scale = rng:NextNumber(1.2, 1.7) })
			end
		end

		--[[
			EL LAGO: un muelle de tablones (nuevo) que entra en el agua, con
			una banca al final, juncos en la orilla, nenufares y un barquito.
		]]
		local toLake = (lagoAt - Lobby.ORIGIN) * Vector3.new(1, 0, 1)
		toLake = toLake.Unit
		local across = Vector3.new(-toLake.Z, 0, toLake.X)
		local ground = Lobby.ORIGIN.Y
		local pierStart = Vector3.new(lagoAt.X, ground, lagoAt.Z) - toLake * 82
		local pierEnd = Vector3.new(lagoAt.X, ground, lagoAt.Z) - toLake * 50
		local wood = rgb(176, 128, 84)
		local deck = bar(model, "Pier", (pierStart + pierEnd) / 2 + Vector3.new(0, 0.25, 0), toLake, (pierEnd - pierStart).Magnitude, 5, 0.5, wood, Enum.Material.Wood)
		deck.CanCollide = true
		for k = 0, 3 do
			local at = pierStart:Lerp(pierEnd, k / 3)
			for _, sgn in ipairs({ -1, 1 }) do
				local post = Scenery.block(model, at + across * (sgn * 2.3) - Vector3.new(0, 0.6, 0), Vector3.new(0.6, 2.2, 0.6), rgb(126, 92, 62), 0, Enum.Material.Wood)
				post.Name = "PierPost"
			end
		end
		local benchAt = pierEnd - toLake * 2 + Vector3.new(0, 0.5, 0)
		decor("banca", model, CFrame.lookAt(benchAt, benchAt + toLake), { palette = "bosque", yaw = 0 })
		for k = 1, 3 do
			local a = k * 1.7 + 0.4
			local shore = Vector3.new(lagoAt.X, ground, lagoAt.Z) + Vector3.new(math.cos(a) * 73, 0, math.sin(a) * 73)
			decor("juncos", model, CFrame.new(shore), { palette = "bosque", scale = 1.6 })
		end
		for k = 1, 2 do
			local a = k * 2.6
			local pad = Vector3.new(lagoAt.X, lagoAt.Y + 1.02, lagoAt.Z) + Vector3.new(math.cos(a) * 34, 0, math.sin(a) * 34)
			decor("nenufar", model, CFrame.new(pad), { palette = "bosque", scale = 2 })
		end
		decor("barco", model, CFrame.new(Vector3.new(lagoAt.X, ground - 0.4, lagoAt.Z) + across * 22), { scale = 2.2 })

		-- Globos en el cielo, en vez de las formas que flotaban sueltas.
		for k, spot in ipairs({ Vector3.new(-150, 34, 120), Vector3.new(160, 52, -40) }) do
			decor("globo", model, CFrame.new(Lobby.ORIGIN + spot), { palette = k == 2 and "pastel" or "bosque", scale = 2.4 })
		end
	end

	--[[
		OPTIMIZACION: lo que solo adorna no participa en la fisica ni en los
		rayos (CanQuery/CanTouch), y lo pequeno no echa sombra. El lobby
		tiene cientos de piezas de decorado y esto es gratis de quitar.
	]]
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			if not d.CanCollide then
				d.CanTouch = false
				d.CanQuery = false
			end
			local size = d.Size
			if math.max(size.X, size.Y, size.Z) < 2.5 then
				d.CastShadow = false
			end
		end
	end

	-- Donde aparece quien entra: en la plaza, al sur del disco.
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

-- El ritmo al que late la plaza (la musica del lobby va a este tempo).
Lobby.BEAT_BPM = 120

--[[
	La linea viva: da la vuelta a la plaza por el borde, en zigzag, y se
	dibuja sola como en el juego: crece tramo a tramo con su cabeza
	delante, recoge los diamantes que hay en el camino, pasa por dos cajas
	checkpoint, y al cerrar la vuelta se apaga y vuelve a empezar.
]]
--[[
	Redondea las esquinas de un camino cerrado: cada vertice se cambia por
	un arco corto (Bezier) que entra y sale en la misma direccion. Un giro
	de 90 grados en seco se ve agresivo aunque este bien dibujado; esto es
	lo que lo hace suave. `radius` es cuanto se recorta de cada lado.
]]
local function roundCorners(points, radius, steps)
	local closed = (points[1] - points[#points]).Magnitude < 0.01
	local src = closed and table.move(points, 1, #points - 1, 1, {}) or points
	local n = #src
	if n < 3 then
		return points
	end
	local out = {}
	for i = 1, n do
		local prev = src[(i - 2) % n + 1]
		local v = src[i]
		local next_ = src[i % n + 1]
		local inDir, outDir = v - prev, next_ - v
		local inLen, outLen = inDir.Magnitude, outDir.Magnitude
		if inLen < 0.01 or outLen < 0.01 then
			table.insert(out, v)
		else
			local r = math.min(radius, inLen / 2, outLen / 2)
			local a = v - inDir.Unit * r
			local b = v + outDir.Unit * r
			for s = 0, steps do
				local k = s / steps
				-- Bezier cuadratica: a -> v -> b.
				table.insert(out, (a:Lerp(v, k)):Lerp(v:Lerp(b, k), k))
			end
		end
	end
	if closed then
		table.insert(out, out[1])
	end
	return out
end

function Lobby.livePath()
	local points = {}
	local lo, hi = 14.5, 25.5
	local corners = { { lo, lo }, { hi, lo }, { hi, hi }, { lo, hi } }
	for c = 1, 4 do
		local a, b = corners[c], corners[c % 4 + 1]
		local steps = 5
		for s = 0, steps - 1 do
			local k0, k1 = s / steps, (s + 1) / steps
			local x0, y0 = a[1] + (b[1] - a[1]) * k0, a[2] + (b[2] - a[2]) * k0
			local x1, y1 = a[1] + (b[1] - a[1]) * k1, a[2] + (b[2] - a[2]) * k1
			-- Hacia adentro de la plaza, en los tramos impares.
			local inward = (s % 2 == 1) and 0.45 or 0
			local nx, ny = 20 - (x0 + x1) / 2, 20 - (y0 + y1) / 2
			local len = math.sqrt(nx * nx + ny * ny)
			nx, ny = nx / len * inward, ny / len * inward
			table.insert(points, Lobby.at(x0 + nx, y0 + ny, 0.2))
			table.insert(points, Lobby.at(x1 + nx, y1 + ny, 0.2))
		end
	end
	table.insert(points, points[1])
	-- Los giros se redondean: la linea gira como gira una linea de verdad.
	return roundCorners(points, 2.2, 5)
end

function Lobby.buildLife(parent, lobbyModel)
	local model = Instance.new("Model")
	model.Name = "LobbyLife"
	local items = {}
	local rng = Random.new(77)
	local top = Lobby.ORIGIN
	local span = 22 * Lobby.U
	local beat = 60 / Lobby.BEAT_BPM

	-- Mariposas sobre el parque, de los colores del hub.
	for i = 1, 10 do
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(4, 18) * Lobby.U
		Scenery.butterfly(model, items, top + Vector3.new(math.cos(a) * r, rng:NextNumber(2, 4), math.sin(a) * r), rng, FLOATER_COLORS[(i % #FLOATER_COLORS) + 1])
	end

	--[[
		El cielo: nubes a varias alturas que cruzan despacio (las mueve
		Scenery.cloud) y un sol. Ya no hay nubes por debajo: ahi abajo hay
		un parque, y verlas desde arriba quedaria raro.
	]]
	--[[
		Nubes del cielo, propias del lobby: las del paisaje miden 10-18
		studs y a 100 de altura no se veian, parecian motas. Estas son
		gordas (50-110 studs), de varios bultos, y cruzan despacio.
	]]
	for _ = 1, 12 do
		local y = top.Y + rng:NextNumber(90, 190)
		local z = top.Z + rng:NextNumber(-620, 620)
		local minX, maxX = top.X - 780, top.X + 780
		local group = Instance.new("Model")
		group.Name = "SkyCloud"
		group.Parent = model
		local w = rng:NextNumber(50, 110)
		local blanco = rgb(252, 253, 255)
		local origin = Vector3.new(rng:NextNumber(minX, maxX), y, z)
		-- Varios bultos de distinto tamano: una nube de dibujo, no un ladrillo.
		for _, b in ipairs({
			{ Vector3.zero, Vector3.new(w, w * 0.34, w * 0.6) },
			{ Vector3.new(w * 0.3, w * 0.1, 0), Vector3.new(w * 0.52, w * 0.4, w * 0.5) },
			{ Vector3.new(-w * 0.28, w * 0.07, w * 0.05), Vector3.new(w * 0.46, w * 0.34, w * 0.44) },
			{ Vector3.new(w * 0.05, w * 0.17, -w * 0.04), Vector3.new(w * 0.4, w * 0.36, w * 0.38) },
		}) do
			local p = Scenery.block(group, origin + b[1], b[2], blanco, 0, Enum.Material.Neon)
			p.CastShadow = false
			p.CanCollide = false
			p.Transparency = 0.06
		end
		local drift = rng:NextNumber(2.5, 5)
		local ancho = maxX - minX
		table.insert(items, {
			update = function(now)
				local x = minX + ((origin.X - minX) + now * drift) % ancho
				group:PivotTo(CFrame.new(x, y, z))
			end,
		})
	end

	do
		-- Un sol de dibujo: bola brillante con dos halos cada vez mas
		-- tenues. Cruza el cielo muy despacio, pero lo justo para notarlo.
		local sunAt = top + Vector3.new(0, 300, -620)
		-- El nucleo, blanco puro: es lo que hace que se lea como sol y no
		-- como una pelota amarilla pegada al cielo.
		local sun = Scenery.block(model, sunAt, Vector3.new(120, 120, 120), rgb(255, 253, 240), 0, Enum.Material.Neon)
		sun.Shape = Enum.PartType.Ball
		sun.CastShadow = false
		sun.CanCollide = false
		local halos = {}
		for i = 1, 4 do
			local d = 120 + i * 48
			local halo = Scenery.block(model, sunAt, Vector3.new(d, d, d), rgb(255, 240, 186), 0, Enum.Material.Neon)
			halo.Shape = Enum.PartType.Ball
			halo.CastShadow = false
			halo.CanCollide = false
			-- El resplandor se apaga hacia fuera, no de golpe.
			halo.Transparency = 0.35 + (i - 1) * 0.15
			halos[i] = halo
		end
		table.insert(items, {
			update = function(now)
				-- Una vuelta entera cada ocho minutos: se mueve, pero no marea.
				local a = now * (math.pi * 2 / 480)
				local at = top + Vector3.new(math.sin(a) * 640, 260 + math.cos(a * 0.5) * 70, -math.cos(a) * 640)
				sun.CFrame = CFrame.new(at)
				for _, halo in ipairs(halos) do
					halo.CFrame = CFrame.new(at)
				end
			end,
		})
	end

	local function spinningGem(at, size, color, speed)
		local gem = Scenery.block(model, at, Vector3.new(size, size, size), color, 0, Enum.Material.Neon)
		gem.CastShadow = false
		local phase = rng:NextNumber(0, math.pi * 2)
		table.insert(items, {
			update = function(now)
				if gem.Transparency < 1 then
					gem.CFrame = CFrame.new(at + Vector3.new(0, math.sin(now * 1.4 + phase) * 0.35, 0))
						* CFrame.Angles(0, now * speed + phase, 0) * PathBuilder.DIAMOND_TILT
				end
			end,
		})
		return gem
	end

	--[[
		Lineas lejanas: companeras de ambiente. Corren por circuitos muy
		lejos del archipielago, a distintas alturas, recogiendo gemas. No
		se puede llegar a ellas: estan para que el mundo se sienta habitado
		y no termine en el borde de la plaza.
	]]
	-- Tres bastan (antes seis): se mueven cada frame.
	for k = 1, 3 do
		local radius = 230 + k * 70
		local height = ({ 34, -18, 62, 16, 90, -42 })[k]
		local color = ({
			rgb(90, 200, 255), rgb(255, 150, 80), rgb(170, 130, 245),
			rgb(120, 230, 160), rgb(255, 110, 146), rgb(255, 208, 96),
		})[k]
		-- Un circuito en zigzag alrededor de la plaza, como una ruta de verdad.
		local pts, steps = {}, 14 + k
		for i = 0, steps do
			local a = (i / steps) * math.pi * 2
			local rr = radius + ((i % 2 == 0) and 30 or -30)
			pts[i + 1] = top + Vector3.new(math.cos(a) * rr, height, math.sin(a) * rr)
		end
		pts = roundCorners(pts, 18, 4)
		local lengths, total = {}, 0
		for i = 1, #pts - 1 do
			lengths[i] = (pts[i + 1] - pts[i]).Magnitude
			total += lengths[i]
		end
		local function posAt(d)
			d = d % total
			for i = 1, #pts - 1 do
				if d <= lengths[i] then
					return pts[i] + (pts[i + 1] - pts[i]).Unit * d
				end
				d -= lengths[i]
			end
			return pts[1]
		end
		-- La cabeza y la estela. Grandes: a esa distancia, algo pequeno no
		-- se ve. La estela se afina y se apaga hacia atras.
		local tail = {}
		local size = 6.5
		for i = 1, 16 do
			local s = size * (1 - (i - 1) / 22)
			local p = Scenery.block(model, top, Vector3.new(s, s * 0.34, s), color, 0, Enum.Material.Neon)
			p.CastShadow = false
			p.CanCollide = false
			p.Transparency = 0.05 + (i - 1) * 0.055
			tail[i] = p
		end
		-- Gemas repartidas por el circuito, que se apagan al pasar la linea.
		local far = {}
		for i = 1, 7 do
			local at = posAt(total * (i / 7)) + Vector3.new(0, 5, 0)
			far[i] = { gem = spinningGem(at, 4.5, rgb(255, 208, 96), 1.6), at = total * (i / 7) }
		end
		local speed = 26 + k * 4
		table.insert(items, {
			update = function(now)
				local d = now * speed + k * 180
				for i, p in ipairs(tail) do
					local at = posAt(d - (i - 1) * 5)
					local ahead = posAt(d - (i - 1) * 5 + 1)
					p.CFrame = CFrame.lookAt(at, ahead)
				end
				local vuelta = math.floor((d % (total * 2)) / total)
				for _, g in ipairs(far) do
					-- Se recogen al pasar y vuelven en la siguiente vuelta.
					local dist = (d % total) - g.at
					if dist >= 0 and dist < 6 then
						g.gem.Transparency = 1
					elseif vuelta == 0 and dist < -20 then
						g.gem.Transparency = 0
					end
				end
			end,
		})
	end

	--[[
		La linea viva. Las cuatro esquinas de la plaza llevan a los cuatro
		mundos, asi que SE TURNAN: sale una del bosque, da la vuelta entera,
		se apaga, y solo entonces arranca la de la noche, y asi. Cada turno
		pinta la linea del color de su mundo.

		Las piezas son las mismas en los cuatro turnos (unas 160): lo unico
		que cambia es desde donde se empieza a contar y de que color se
		pinta. Dibujar cuatro recorridos a la vez serian casi mil partes
		para que solo se vea una.
	]]
	do
		local path = Lobby.livePath()
		local width, height = 1.5, 0.4
		local turns = {}
		for _, world in ipairs(Lobby.WORLDS) do
			table.insert(turns, Config.themes[world.id].trail)
		end
		local segments = {}
		local total = 0
		for i = 1, #path - 1 do
			local a, b = path[i], path[i + 1]
			local length = (b - a).Magnitude
			local part = Scenery.block(model, a, Vector3.new(width, height, width), turns[1])
			part.CastShadow = false
			part.Transparency = 1
			segments[i] = { part = part, a = a, b = b, length = length, from = total }
			total += length
		end
		local head = Scenery.block(model, path[1], Vector3.new(width + 0.3, height + 0.2, width + 0.3), turns[1])
		head.CastShadow = false

		--[[
			Diez diamantes repartidos por DISTANCIA, como en un nivel de
			verdad. Antes se ponia uno cada seis tramos y, al redondear los
			giros, los tramos se multiplicaron: por eso de pronto habia el
			doble y saturaban la plaza.
		]]
		local gems = {}
		local function pointAt(d)
			for _, s in ipairs(segments) do
				if d >= s.from and d <= s.from + s.length then
					return s.a + (s.b - s.a).Unit * (d - s.from)
				end
			end
			return segments[1].a
		end
		for i = 1, 10 do
			local at = total * ((i - 0.5) / 10)
			table.insert(gems, { gem = spinningGem(pointAt(at) + Vector3.new(0, 2.4, 0), 1.3, rgb(255, 200, 70), 2), at = at })
		end
		local boxes = {
			{ x = pointAt(total * 0.22).X, z = pointAt(total * 0.22).Z, y = top.Y + 1.6, kind = "heart" },
			{ x = pointAt(total * 0.72).X, z = pointAt(total * 0.72).Z, y = top.Y + 1.6, kind = "heart" },
		}
		PathBuilder.buildCheckpoints(model, boxes, 0)

		local speed = 16
		local hold = 2.5
		local loop = total / speed + hold
		local lastLap = -1
		table.insert(items, {
			update = function(now)
				local lap = math.floor(now / loop)
				local d = (now - lap * loop) * speed
				-- De quien es el turno: una vuelta cada mundo, por orden.
				local turn = lap % #turns
				local start = total * (turn / #turns)
				if lap ~= lastLap then
					lastLap = lap
					local color = turns[turn + 1]
					head.Color = color
					for _, s in ipairs(segments) do
						s.part.Color = color
					end
					for _, g in ipairs(gems) do
						g.gem.Transparency = 0
					end
				end
				local fading = d > total
				for _, s in ipairs(segments) do
					-- Cuanto lleva recorrido este tramo CONTANDO desde la
					-- esquina de este turno (la vuelta da la vuelta entera).
					local rel = (s.from - start + total) % total
					local along = math.clamp(d - rel, 0, s.length)
					if along <= 0 then
						s.part.Transparency = 1
					else
						--[[
							La regla de la esquina, igual que en el juego: el tramo
							que TERMINA se queda con el cubo de la esquina (se alarga
							medio ancho pasado su final) y el que empieza arranca en
							su sitio, sin sobresalir hacia atras. Antes los dos
							ocupaban ese mismo cubo y las caras peleaban entre si:
							eso era el recorte que se veia en cada giro.
						]]
						local dir = (s.b - s.a).Unit
						local extend = (along >= s.length) and width / 2 or 0
						local length = math.max(along + extend, 0.01)
						local center = s.a + dir * (length / 2)
						s.part.Size = Vector3.new(width, height, length)
						s.part.CFrame = CFrame.lookAt(center, center + dir)
						s.part.Transparency = fading and math.clamp((d - total) / (hold * speed), 0, 1) or 0
					end
				end
				local hd = (start + math.clamp(d, 0, total)) % total
				for _, s in ipairs(segments) do
					if hd >= s.from and hd <= s.from + s.length then
						head.CFrame = CFrame.new(s.a + (s.b - s.a).Unit * (hd - s.from))
						break
					end
				end
				head.Transparency = fading and 1 or 0
				for _, g in ipairs(gems) do
					-- Se recoge cuando la cabeza pasa por encima, contando
					-- desde la esquina de este turno.
					local rel = (g.at - start + total) % total
					if g.gem.Transparency == 0 and d >= rel then
						g.gem.Transparency = 1
					end
				end
			end,
		})
	end

	if lobbyModel then
		for _, obj in ipairs(lobbyModel:GetDescendants()) do
			if obj.Name == "GemAnchor" then
				spinningGem(obj.CFrame.Position, 3.6, Lobby.theme.corner, 0.9)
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
				spinningGem(obj.CFrame.Position, 2.4, worldTheme.corner, 1.3)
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
			elseif obj.Name == "Spin" then
				-- El brillo del disco gira, como un vinilo sonando.
				local base = obj.CFrame
				table.insert(items, {
					update = function(now)
						obj.CFrame = base * CFrame.Angles(0, now * 1.2, 0)
					end,
				})
			elseif obj.Name == "BeatTile" then
				-- Laten al pulso: cada golpe se encienden y se apagan, en ola.
				local index = obj:GetAttribute("Index") or 0
				local size = obj.Size
				table.insert(items, {
					update = function(now)
						local k = 1 - ((now / beat + index / 20) % 1)
						obj.Transparency = 0.55 - k * 0.55
						obj.Size = Vector3.new(size.X, size.Y * (1 + k * 0.4), size.Z * (1 + k * 0.4))
					end,
				})
			elseif obj.Name == "DanceTile" then
				-- La pista: cada baldosa cambia de color en cada golpe, en un
				-- patron que sale de su sitio (no del azar).
				local i, j = obj:GetAttribute("I") or 0, obj:GetAttribute("J") or 0
				local base = obj.Color
				local lastBeat = -1
				table.insert(items, {
					update = function(now)
						local b = math.floor(now / beat)
						if b ~= lastBeat then
							lastBeat = b
							local pick = (i * 3 + j * 5 + b) % 6
							if pick < #BEAT_COLORS and (i + j + b) % 2 == 0 then
								obj.Color = BEAT_COLORS[pick + 1]
								obj.Material = Enum.Material.Neon
							else
								obj.Color = base
								obj.Material = Enum.Material.SmoothPlastic
							end
						end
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
