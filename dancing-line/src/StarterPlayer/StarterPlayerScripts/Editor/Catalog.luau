--[[
	Catalog
	El catalogo de piezas (categorias, estructuras parametricas, prefabs),
	los materiales, los pasos de rejilla y las animaciones de Stage con su
	nombre para la gente. Datos y constructores: no toca el estado.

	Parte del editor (ver Editor/init.luau).
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Scenery = require(Modules:WaitForChild("Scenery"))
local Config = require(Modules:WaitForChild("Config"))

local Catalog = {}

----------------------------------------------------------------------
-- Catalogo de piezas basicas (E2). Cada pieza: forma, tamano por defecto
-- y como se apoya (la base queda sobre la capa).
----------------------------------------------------------------------

--[[
	Una pieza es: una parte (shape + size), o un constructor de varias
	partes (build(model, at, rng, theme), con los mismos constructores que
	siembran el paisaje de los niveles), o un prefab (un Model guardado en
	ReplicatedStorage.Prefabs desde Studio). Las de varias partes se
	colocan como un Model, que se mueve y se anima entero.
]]

local function themed(worldId)
	return Config.themes[worldId]
end

-- Nube estatica: tres bloques blancos que emiten un poco.
local function cloud(model, at, rng)
	local white = Color3.fromRGB(226, 234, 240)
	local w = rng:NextNumber(10, 16)
	Scenery.block(model, at + Vector3.new(0, 6, 0), Vector3.new(w, 3.6, w * 0.55), white, 0, Enum.Material.Neon).CastShadow = false
	Scenery.block(model, at + Vector3.new(w * 0.28, 7.8, 0.4), Vector3.new(w * 0.5, 3.4, w * 0.42), white, 0, Enum.Material.Neon).CastShadow = false
	Scenery.block(model, at + Vector3.new(-w * 0.25, 7.3, -0.3), Vector3.new(w * 0.42, 3, w * 0.38), white, 0, Enum.Material.Neon).CastShadow = false
end

local function pyramid(model, at, rng, theme)
	local s = rng:NextNumber(8, 12)
	local color = Scenery.tint(theme.ground, -0.1)
	for _, k in ipairs({ -1, 1 }) do
		local wedge = Instance.new("WedgePart")
		wedge.Anchored = true
		wedge.CanCollide = false
		wedge.Material = Enum.Material.SmoothPlastic
		wedge.Color = color
		wedge.Size = Vector3.new(s, s * 0.8, s / 2)
		wedge.CFrame = CFrame.new(at + Vector3.new(0, s * 0.4, k * s / 4)) * CFrame.Angles(0, k == 1 and math.pi or 0, 0)
		wedge.Parent = model
	end
end

-- Estructuras: parametrizadas para no armarlas bloque a bloque.
local function stairs(model, at, _, theme)
	for i = 0, 5 do
		Scenery.block(model, at + Vector3.new(i * 2, 0.5 + i * 1, 0), Vector3.new(2, 1 + i * 2, 4), theme.path)
	end
end

local function arch(model, at, _, theme)
	Scenery.block(model, at + Vector3.new(-4, 5, 0), Vector3.new(2, 10, 2), theme.trail)
	Scenery.block(model, at + Vector3.new(4, 5, 0), Vector3.new(2, 10, 2), theme.trail)
	Scenery.block(model, at + Vector3.new(0, 10.5, 0), Vector3.new(10, 1.5, 2), theme.trail)
end

local function bridge(model, at, _, theme)
	local deck = Scenery.block(model, at + Vector3.new(0, 0.5, 0), Vector3.new(14, 1, 6), theme.path)
	deck:SetAttribute("Floor", true)
	Scenery.block(model, at + Vector3.new(0, 1.6, 3.2), Vector3.new(14, 1.2, 0.4), theme.edge)
	Scenery.block(model, at + Vector3.new(0, 1.6, -3.2), Vector3.new(14, 1.2, 0.4), theme.edge)
end

local function tunnel(model, at, _, theme)
	Scenery.block(model, at + Vector3.new(0, 4, 4.5), Vector3.new(10, 8, 1), theme.edge)
	Scenery.block(model, at + Vector3.new(0, 4, -4.5), Vector3.new(10, 8, 1), theme.edge)
	Scenery.block(model, at + Vector3.new(0, 8.5, 0), Vector3.new(10, 1, 10), theme.edge)
end

--[[
	EL FINAL DEL NIVEL, como en el original: la linea se mete por un tunel
	largo, como si la montana se abriera. Es decorado: el nivel se acaba
	donde pongas la META (dentro del tunel, por ejemplo). Nada se pone solo.

	Mira hacia +X; con R se gira a donde haga falta. Trae su propio suelo
	marcado "Suelo", para que la linea lo pueda recorrer.

	El truco de la profundidad no son 300 piezas: cada tramo del tunel es un
	poco mas oscuro que el anterior, asi que el fondo se pierde solo. Y para
	que al entrar se apague la luz (lo que en el original hace que parezca
	que te tragan), se pone una "Clave de cielo" en el segundo en que la
	linea entra: no hace falta nada nuevo, las piezas ya se combinan.
]]
local TUNNEL_LENGTH = 84
local TUNNEL_SECTIONS = 7

local function finalTunnel(model, at, _, theme)
	local width = Config.pathWidth + 6
	local height = 13
	local rock = Scenery.tint(theme.ground, -0.12)
	local deep = Scenery.tint(theme.edge, -0.1)
	local step = TUNNEL_LENGTH / TUNNEL_SECTIONS

	--[[
		El suelo del tunel. Va 0.75 por debajo de la capa para no quedar a
		la misma altura que otro suelo puesto a ras: dos caras iguales a la
		misma altura parpadean. Su cara de arriba queda justo en la capa,
		que es donde la pisa la linea.
	]]
	local floor = Scenery.block(model, at + Vector3.new(TUNNEL_LENGTH / 2, -0.75, 0),
		Vector3.new(TUNNEL_LENGTH, 1.5, width), theme.path)
	floor:SetAttribute("Floor", true)

	for i = 0, TUNNEL_SECTIONS - 1 do
		local k = i / math.max(TUNNEL_SECTIONS - 1, 1)
		local tone = rock:Lerp(deep, k)
		local mid = at + Vector3.new(step * (i + 0.5), 0, 0)
		for _, side in ipairs({ -1, 1 }) do
			Scenery.block(model, mid + Vector3.new(0, height / 2, side * (width / 2 + 1)),
				Vector3.new(step, height, 2), tone)
		end
		Scenery.block(model, mid + Vector3.new(0, height + 0.75, 0),
			Vector3.new(step, 1.5, width + 4), tone)
		-- Un nervio cada dos tramos: los anillos del tubo del original.
		if i % 2 == 1 then
			local rib = Scenery.tint(tone, -0.06)
			for _, side in ipairs({ -1, 1 }) do
				Scenery.block(model, mid + Vector3.new(0, height / 2, side * (width / 2 + 2.2)),
					Vector3.new(1.4, height + 1, 1.2), rib)
			end
			Scenery.block(model, mid + Vector3.new(0, height + 1.6, 0),
				Vector3.new(1.4, 1.2, width + 6), rib)
		end
	end
	-- La boca: el marco de piedra por el que entra, un poco mas grueso.
	local frame = Scenery.tint(theme.ground, -0.04)
	for _, side in ipairs({ -1, 1 }) do
		Scenery.block(model, at + Vector3.new(1, height / 2 + 1, side * (width / 2 + 3)),
			Vector3.new(4, height + 4, 4), frame)
	end
	Scenery.block(model, at + Vector3.new(1, height + 3, 0),
		Vector3.new(4, 4, width + 10), frame)
end

--[[
	La montana abriendose: la pared de roca con el hueco. Se pone pegada a
	la boca del tunel cuando se quiere que parezca que el tunel entra en
	algo, y no un tubo en el aire.
]]
local function mountainMouth(model, at, rng, theme)
	local width = Config.pathWidth + 12
	local height = 15
	local rock = Scenery.tint(theme.ground, -0.08)
	local span = rng:NextNumber(46, 60)
	local tall = rng:NextNumber(34, 46)
	-- Los dos costados y el dintel; el hueco queda en medio.
	for _, side in ipairs({ -1, 1 }) do
		local w = (span - width) / 2
		Scenery.block(model, at + Vector3.new(0, tall / 2, side * (width + w) / 2),
			Vector3.new(7, tall, w), rock)
	end
	Scenery.block(model, at + Vector3.new(0, (tall + height) / 2, 0),
		Vector3.new(7, tall - height, width), rock)
	-- Dos cunas arriba para que la pared no acabe en un corte recto.
	for _, side in ipairs({ -1, 1 }) do
		local wedge = Instance.new("WedgePart")
		wedge.Anchored = true
		wedge.CanCollide = false
		wedge.CastShadow = false
		wedge.Material = Enum.Material.Slate
		wedge.Color = Scenery.tint(rock, -0.04)
		wedge.Size = Vector3.new(7, rng:NextNumber(8, 16), span / 2)
		wedge.CFrame = CFrame.new(at + Vector3.new(0, tall + wedge.Size.Y / 2, side * span / 4))
			* CFrame.Angles(0, side == 1 and math.pi or 0, 0)
		wedge.Parent = model
	end
end

local function column(model, at, _, theme)
	local p = Scenery.block(model, at + Vector3.new(0, 6, 0), Vector3.new(12, 3, 3), theme.path)
	p.Shape = Enum.PartType.Cylinder
	p.CFrame = CFrame.new(at + Vector3.new(0, 6, 0)) * CFrame.Angles(0, 0, math.rad(90))
	Scenery.block(model, at + Vector3.new(0, 0.4, 0), Vector3.new(4, 0.8, 4), theme.pathAlt)
	Scenery.block(model, at + Vector3.new(0, 12.4, 0), Vector3.new(4, 0.8, 4), theme.pathAlt)
end

local CATEGORIES = {
	{ id = "basicos", label = "Básicos", items = {
		{ id = "block", label = "Bloque", shape = "Block", size = Vector3.new(4, 4, 4) },
		{ id = "slab", label = "Losa", shape = "Block", size = Vector3.new(4, 1, 4) },
		{ id = "wall", label = "Muro", shape = "Block", size = Vector3.new(8, 6, 1) },
		{ id = "pillar", label = "Pilar", shape = "Block", size = Vector3.new(2, 10, 2) },
		{ id = "wedge", label = "Rampa", shape = "Wedge", size = Vector3.new(4, 4, 6) },
		{ id = "cylinder", label = "Cilindro", shape = "Cylinder", size = Vector3.new(4, 4, 4) },
		{ id = "ball", label = "Esfera", shape = "Ball", size = Vector3.new(4, 4, 4) },
		{ id = "floor", label = "Suelo (se pisa)", shape = "Block", size = Vector3.new(6, 1, 6), floor = true },
		{ id = "spike", label = "Pincho (mata)", shape = "Wedge", size = Vector3.new(2, 3, 2), solid = true },
		{ id = "gem", label = "Gema", shape = "Block", size = Vector3.new(1.5, 1.5, 1.5), material = "Neon", tilt = true },
	} },
	{ id = "estructuras", label = "Estructuras", items = {
		{ id = "stairs", label = "Escalera", build = stairs, size = Vector3.new(12, 12, 4) },
		{ id = "arch", label = "Arco", build = arch, size = Vector3.new(10, 11, 2) },
		{ id = "bridge", label = "Puente", build = bridge, size = Vector3.new(14, 2, 6) },
		{ id = "tunnel", label = "Túnel", build = tunnel, size = Vector3.new(10, 9, 10) },
		{ id = "column", label = "Columna", build = column, size = Vector3.new(4, 13, 4) },
		-- El final del nivel (ver finalTunnel): el tunel largo por el que
		-- sale la linea (la META la pones tu), y la pared de roca con el hueco.
		{ id = "finalTunnel", label = "Túnel final", build = finalTunnel, size = Vector3.new(TUNNEL_LENGTH, 18, Config.pathWidth + 16) },
		{ id = "mountainMouth", label = "Boca de montaña", build = mountainMouth, size = Vector3.new(7, 46, 60) },
	} },
	{ id = "bosque", label = "Bosque", world = "bosque", items = {
		{ id = "tree", label = "Árbol", size = Vector3.new(8, 12, 8), build = function(m, at, rng, theme) Scenery.tree(m, at, rng, theme, nil) end },
		{ id = "fruitTree", label = "Árbol con fruta", size = Vector3.new(9, 13, 9), build = function(m, at, rng, theme) Scenery.tree(m, at, rng, theme, Color3.fromRGB(232, 76, 70)) end },
		{ id = "bush", label = "Mata", size = Vector3.new(4, 3, 4), build = Scenery.bush },
		{ id = "flowers", label = "Flores", size = Vector3.new(4, 1, 4), build = Scenery.flowers },
		{ id = "lamp", label = "Farola", size = Vector3.new(2, 14, 2), build = function(m, at) Scenery.lamp(m, at) end },
		{ id = "bench", label = "Banca", size = Vector3.new(5, 3, 2), build = function(m, at) Scenery.bench(m, at, 0) end },
		{ id = "cloud", label = "Nube", size = Vector3.new(14, 10, 8), build = cloud },
	} },
	{ id = "noche", label = "Noche", world = "noche", items = {
		{ id = "crystal", label = "Cristal", size = Vector3.new(3, 10, 3), build = Scenery.prop },
		{ id = "cloudN", label = "Nube", size = Vector3.new(14, 10, 8), build = cloud },
	} },
	{ id = "cueva", label = "Cueva", world = "cueva", items = {
		{ id = "caveProp", label = "Cristal / roca", size = Vector3.new(6, 8, 6), build = Scenery.prop },
	} },
	{ id = "desierto", label = "Desierto", world = "desierto", items = {
		{ id = "desertProp", label = "Pilar / mata", size = Vector3.new(4, 14, 4), build = Scenery.prop },
		{ id = "pyramid", label = "Pirámide", size = Vector3.new(12, 10, 12), build = pyramid },
	} },
	-- Marcadores: no se ven en el juego, solo dicen "en este segundo la
	-- camara / el cielo cambian a esto" (claves de Stage).
	{ id = "keys", label = "Marcadores", items = {
		--[[
			LO QUE HACE EL NIVEL (ver Run y el README, "EL MODELO NUEVO"). No
			hay camino: la línea sale del INICIO (hacia su cara frontal; R la
			gira), se gana tocando una META, y gira cuando el jugador toca. Un
			GIRO no gira solo: si el jugador toca dentro de su caja (de toque)
			o en su tramo de la canción (de momento), el giro va a su lado en
			vez de alternar. Ninguno de estos se ve en el juego.
		]]
		{ id = "start", label = "Inicio", shape = "Block", size = Vector3.new(4, 1, 4), key = "Start", material = "Neon" },
		{ id = "finish", label = "Meta", shape = "Block", size = Vector3.new(6, 2, 6), key = "Finish", material = "Neon" },
		{ id = "turnRight", label = "Giro de toque →", shape = "Block", size = Vector3.new(6, 1, 6), key = "TurnHere", side = 1, material = "Neon" },
		{ id = "turnLeft", label = "Giro de toque ←", shape = "Block", size = Vector3.new(6, 1, 6), key = "TurnHere", side = -1, material = "Neon" },
		{ id = "turnWhenRight", label = "Giro de momento →", shape = "Ball", size = Vector3.new(2, 2, 2), key = "TurnWhen", side = 1, material = "Neon" },
		{ id = "turnWhenLeft", label = "Giro de momento ←", shape = "Ball", size = Vector3.new(2, 2, 2), key = "TurnWhen", side = -1, material = "Neon" },
		{ id = "speedHere", label = "Velocidad (al pisar)", shape = "Block", size = Vector3.new(4, 1, 4), key = "SpeedHere", material = "Neon" },
		{ id = "speedWhen", label = "Velocidad (en el segundo)", shape = "Ball", size = Vector3.new(2, 2, 2), key = "SpeedWhen", material = "Neon" },
		{ id = "cameraKey", label = "Clave de cámara", shape = "Ball", size = Vector3.new(3, 3, 3), key = "CameraKey", material = "Neon" },
		{ id = "skyKey", label = "Clave de cielo", shape = "Ball", size = Vector3.new(3, 3, 3), key = "SkyKey", material = "Neon" },
		{ id = "trigger", label = "Trigger (grupo)", shape = "Block", size = Vector3.new(3, 3, 3), key = "Trigger", material = "Neon" },
		-- E4: el volumen de la pieza es de donde salen las particulas.
		{ id = "emitter", label = "Partículas", shape = "Block", size = Vector3.new(6, 2, 6), key = "Emit", material = "Neon" },
		{ id = "sfx", label = "Sonido", shape = "Ball", size = Vector3.new(2, 2, 2), key = "Sfx", material = "Neon" },
		-- Un texto en pantalla desde el segundo del cursor (para ensenar,
		-- contar algo o avisar de lo que viene).
		{ id = "text", label = "Texto", shape = "Block", size = Vector3.new(4, 1, 2), key = "Text", material = "Neon" },
		-- Lo que se recoge al pasar: un diamante, una corona (hasta 3; tambien
		-- es checkpoint) y una caja checkpoint (con corazon: desde ahi se puede
		-- continuar). Solo existen los que pongas: nada se genera solo.
		{ id = "diamond", label = "Diamante", shape = "Block", size = Vector3.new(1.6, 1.6, 1.6), key = "Diamond", material = "Neon" },
		{ id = "crown", label = "Corona", shape = "Cylinder", size = Vector3.new(0.6, 2.2, 2.2), key = "Crown", material = "Neon" },
		{ id = "checkpoint", label = "Checkpoint", shape = "Block", size = Vector3.new(3, 3, 3), key = "Checkpoint", material = "Glass" },
		--[[
			IMPULSO. Al pisarlo la linea sale lanzada hacia arriba (Rise:
			cuanto sube) y desde ahi cae como una piedra, con su velocidad, y
			se queda en lo primero que encuentre: una plataforma alta, otra mas
			baja, o el vacio. Es lo que permite ir de pilar en pilar. A
			diferencia de los demas marcadores, en el juego SI se ve.
		]]
		{ id = "jump", label = "Impulso", shape = "Cylinder", size = Vector3.new(0.6, 3.4, 3.4), key = "Jump", material = "Neon" },
	} },
	{ id = "prefabs", label = "Mis prefabs", dynamic = true, items = {} },
}

--[[
	DECORADO (Decor.luau): 106 diseños en 11 categorías, hechos solo con
	piezas básicas de Roblox, así que el editor los guarda en el nivel como
	cualquier otra cosa. Sus items ya vienen con el formato del catálogo
	({ id, label, size, build }), por eso entran tal cual.

	Van antes de "Marcadores", que es donde acaba lo de construir y empieza
	lo de señalar. La fila de pestañas se desplaza (ver Interface), así que
	caben todas.

	Ojo con el coste: la isla flotante, la cordillera y el volcán pasan de
	las 100 partes cada uno, y un nivel admite 6000 (LevelData.MAX_PARTS).
	Para el fondo, `detail = 1` los deja a la mitad.
]]
do
	local ok, Decor = pcall(function()
		return require(game:GetService("ReplicatedStorage"):WaitForChild("DancingLine"):WaitForChild("Decor"))
	end)
	if ok and Decor and Decor.CATEGORIES then
		local at = #CATEGORIES + 1
		for i, category in ipairs(CATEGORIES) do
			if category.id == "keys" then
				at = i
				break
			end
		end
		for i, category in ipairs(Decor.CATEGORIES) do
			table.insert(CATEGORIES, at + i - 1, category)
		end
	elseif not ok then
		warn("[Editor] no se pudo cargar el decorado: " .. tostring(Decor))
	end
end
-- Prefabs: Models guardados en ReplicatedStorage.Prefabs (desde Studio,
-- con el plugin). Se leen cada vez que se abre la categoria.
local function prefabItems()
	local folder = game:GetService("ReplicatedStorage"):FindFirstChild("Prefabs")
	local items = {}
	if folder then
		for _, model in ipairs(folder:GetChildren()) do
			if model:IsA("Model") then
				local _, size = model:GetBoundingBox()
				table.insert(items, { id = "prefab:" .. model.Name, label = model.Name, prefab = model, size = size })
			end
		end
	end
	table.sort(items, function(a, b) return a.label < b.label end)
	return items
end

local function findItem(id)
	for _, category in ipairs(CATEGORIES) do
		local items = category.dynamic and prefabItems() or category.items
		for _, item in ipairs(items) do
			if item.id == id then
				item.world = item.world or category.world
				return item, category
			end
		end
	end
	return nil
end

local MATERIALS = { "SmoothPlastic", "Neon", "Glass", "Wood", "Marble", "Ice", "Metal", "Grass", "Sand", "Slate" }

-- Pasos de rejilla, de fino a grueso. Los dos primeros son para rematar
-- detalles (encajar una pieza con otra); 2 y 4 para montar deprisa.
local GRID_STEPS = { 0.1, 0.25, 0.5, 1, 2, 4 }

-- Animaciones de Stage con su nombre para la gente; nil = sin animacion.
local ANIMS = {
	{ id = nil, label = "Ninguna" },
	{ id = "rise", label = "Sube" },
	{ id = "drop", label = "Cae" },
	{ id = "appear", label = "Aparece" },
	{ id = "vanish", label = "Se esfuma" },
	{ id = "slide", label = "Desliza" },
	{ id = "grow", label = "Crece" },
	{ id = "spin", label = "Gira" },
	{ id = "pulse", label = "Late" },
	{ id = "bob", label = "Flota" },
	-- E3: se suman en orden (ver Stage).
	{ id = "move", label = "Mover" },
	{ id = "turn", label = "Rotar" },
	{ id = "scale", label = "Escalar" },
	{ id = "fade", label = "Fundir" },
	{ id = "tint", label = "Color" },
	{ id = "key", label = "Clave" },
}
local EASINGS = { { "out", "suave al final" }, { "in", "suave al inicio" }, { "inout", "suave ambos" }, { "back", "con rebote" }, { "linear", "lineal" } }
-- Los atributos que viajan con una animacion; se limpian al quitarla.
local ANIM_ATTRS = { "Anim", "At", "Duration", "Easing", "From", "Speed", "Amplitude", "Move", "Turn", "Scale", "Fade", "Tint", "Area", "Spread" }
local SLIDE_DISTANCE = 20

Catalog.themed = themed
Catalog.cloud = cloud
Catalog.pyramid = pyramid
Catalog.stairs = stairs
Catalog.arch = arch
Catalog.bridge = bridge
Catalog.tunnel = tunnel
Catalog.column = column
Catalog.CATEGORIES = CATEGORIES
Catalog.prefabItems = prefabItems
Catalog.findItem = findItem
Catalog.MATERIALS = MATERIALS
Catalog.GRID_STEPS = GRID_STEPS
Catalog.ANIMS = ANIMS
Catalog.EASINGS = EASINGS
Catalog.ANIM_ATTRS = ANIM_ATTRS
Catalog.SLIDE_DISTANCE = SLIDE_DISTANCE

return Catalog
