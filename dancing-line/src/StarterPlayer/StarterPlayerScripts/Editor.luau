--[[
	Editor
	El editor de niveles dentro del juego (Bloque 2, E2): la version 3D del
	editor de Geometry Dash, adaptada a la linea. Camara libre, rejilla y
	capas de altura, catalogo de piezas basicas, colocar, seleccionar, mover,
	rotar, escalar, propiedades, borrar, deshacer/rehacer, copiar/pegar,
	guardar y probar.

	Como funciona por dentro: el nivel (LevelData) se construye como un Model
	en el Workspace y TODO se edita sobre las instancias; los datos se
	vuelven a derivar de las instancias al guardar (LevelData.objectsFromModel)
	y en cada punto de deshacer (una foto de los datos). Asi no hay que
	mantener sincronizados datos e instancias a mano, y los atributos de
	Stage (animaciones, solido, suelo...) viajan solos.

	La linea de tiempo (E4): abajo hay un cursor de tiempo con la cancion.
	Un marcador ensena donde esta la linea en ese segundo y el escenario se
	coloca como se veria entonces (Stage.update sobre las mismas
	instancias). Antes de cualquier edicion o foto, todo vuelve a su pose
	neutra (Stage.reset) y despues se vuelve a registrar: asi lo que se
	edita y lo que se guarda es siempre la pose base, nunca la animada.

	Se abre con Editor.start(ctx) y se cierra con Editor.stop(). Mientras
	esta abierto, el juego (LineClient) esta en estado "editing" y no toca
	nada: el editor tiene su propia camara, su propio input y su interfaz.

	Controles:
	  Clic izquierdo      colocar (Construir) / seleccionar (Editar) / borrar (Borrar)
	  Shift + clic        sumar a la seleccion
	  Clic derecho + mover  orbitar la camara
	  Rueda               acercar / alejar
	  W A S D             desplazar la camara      Q / E  girar 45 grados
	  I / O               subir / bajar la camara  Shift  mas rapido
	  Flechas             mover la seleccion un paso     Re Pag / Av Pag  subir / bajar
	  R                   rotar 90 grados               T  volcar 90 grados
	  Supr                borrar la seleccion           F  centrar en la seleccion
	  Ctrl+Z / Ctrl+Y     deshacer / rehacer            Ctrl+C / Ctrl+V  copiar / pegar
	  Ctrl+S              guardar                       Esc  soltar la seleccion
	  Espacio             reproducir / pausar la cancion desde el cursor
	  , / .               cursor al giro anterior / siguiente
	  G                   ver el nivel entero          H    plegar el dock
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local PathBuilder = require(Modules:WaitForChild("PathBuilder"))
local World = require(Modules:WaitForChild("World"))
local Theme = require(Modules:WaitForChild("Theme"))
local Scenery = require(Modules:WaitForChild("Scenery"))
local LevelData = require(Modules:WaitForChild("LevelData"))
local Stage = require(Modules:WaitForChild("Stage"))
local UI = require(script.Parent:WaitForChild("UI"))

local Editor = {}

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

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
local Config = require(Modules:WaitForChild("Config"))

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
		{ id = "cameraKey", label = "Clave de cámara", shape = "Ball", size = Vector3.new(3, 3, 3), key = "CameraKey", material = "Neon" },
		{ id = "skyKey", label = "Clave de cielo", shape = "Ball", size = Vector3.new(3, 3, 3), key = "SkyKey", material = "Neon" },
		{ id = "trigger", label = "Trigger (grupo)", shape = "Block", size = Vector3.new(3, 3, 3), key = "Trigger", material = "Neon" },
	} },
	{ id = "prefabs", label = "Mis prefabs", dynamic = true, items = {} },
}
local LOOK_DIR = Vector3.new(1, 0, 1).Unit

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

local GRID_STEPS = { 0.5, 1, 2, 4 }

-- Medidas de la interfaz (ver buildUI): alto de la barra superior, ancho
-- de las columnas, alto del dock y de la linea de tiempo, y el margen.
local TOP_H, COL_W, DOCK_H, TIMELINE_H, MARGIN = 44, 118, 152, 36, 10

-- Cuanto se puede alejar la camara: un nivel largo mide cientos de studs
-- en diagonal y hay que poder verlo entero.
local MAX_ZOOM = 2500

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
}
local EASINGS = { { "out", "suave al final" }, { "in", "suave al inicio" }, { "inout", "suave ambos" }, { "back", "con rebote" }, { "linear", "lineal" } }
-- Los atributos que viajan con una animacion; se limpian al quitarla.
local ANIM_ATTRS = { "Anim", "At", "Duration", "Easing", "From", "Speed", "Amplitude" }
local SLIDE_DISTANCE = 20

----------------------------------------------------------------------
-- Estado del editor (todo en una tabla: un solo registro)
----------------------------------------------------------------------

local S = nil

--[[
	Un fallo dentro del editor no puede dejarlo mudo: se avisa en la barra
	de estado (una vez, no en cada frame) y el detalle va a la consola. El
	editor sigue en pie para poder guardar lo que haya.
]]
local function report(where, err)
	warn(string.format("[Editor] %s: %s", where, tostring(err)))
	if S and S.status and S.lastError ~= where then
		S.lastError = where
		S.status(string.format("Falló %s. El detalle está en la consola (F9).", where), "danger")
	end
end

-- Envuelve una accion del editor: si revienta, se ve y no se lleva por
-- delante el resto de la sesion.
local function guard(where, fn)
	return function(...)
		local ok, err = pcall(fn, ...)
		if not ok then
			report(where, err)
		end
	end
end

local function deepCopy(value)
	if typeof(value) ~= "table" then
		return value
	end
	local out = {}
	for k, v in pairs(value) do
		out[k] = deepCopy(v)
	end
	return out
end

local function snap(n, step)
	return math.floor(n / step + 0.5) * step
end

-- Numero escrito por una persona: acepta coma decimal ("12,5").
local function parseNumber(text)
	return tonumber((tostring(text):gsub(",", ".")))
end

----------------------------------------------------------------------
-- Escena: ruta, piezas, rejilla, fantasma
----------------------------------------------------------------------

local function buildRoute()
	if S.route then
		S.route:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = "EditorRoute"
	folder.Parent = workspace
	S.route = folder

	local level = LevelData.toLevel(S.data, S.id)
	local ok, err = pcall(function()
		local model, corners, segments, times, speed = PathBuilder.build(folder, level)
		model.Name = "Path"
		local world = World.of(level, times, speed, S.id)
		local theme = Theme.get(level)
		S.theme = theme
		-- La linea de tiempo necesita saber donde esta la linea en cada segundo.
		S.segments = segments
		S.corners = corners
		S.times = times
		S.speed = speed
		S.duration = (times[#times] or 0) + World.TAIL_SECONDS
		S.field = World.isField(level)
		S.surface = S.field and PathBuilder.FIELD_ROUTE_HEIGHT or 0
		if S.showScenery then
			local scenery = Scenery.build(folder, level, world, theme, times)
			scenery.Name = "BaseScenery"
		end
		local surface = World.isField(level) and PathBuilder.FIELD_ROUTE_HEIGHT or 0
		PathBuilder.buildGuide(folder, corners, theme, surface)
		PathBuilder.buildDiamonds(folder, world.diamonds, theme, surface)
		-- Etiquetas de tiempo en cada esquina.
		for i, corner in ipairs(corners) do
			local tag = Instance.new("Part")
			tag.Anchored = true
			tag.CanCollide = false
			tag.Transparency = 1
			tag.Size = Vector3.new(1, 1, 1)
			tag.Position = Vector3.new(corner.X, surface + 1, corner.Z)
			tag.Parent = folder
			local billboard = Instance.new("BillboardGui")
			billboard.Size = UDim2.new(0, 90, 0, 22)
			billboard.StudsOffset = Vector3.new(0, 2.5, 0)
			billboard.AlwaysOnTop = true
			billboard.MaxDistance = 220
			billboard.Parent = tag
			local label = Instance.new("TextLabel")
			label.BackgroundColor3 = Color3.fromRGB(30, 46, 58)
			label.BackgroundTransparency = 0.25
			label.BorderSizePixel = 0
			label.Size = UDim2.new(1, 0, 1, 0)
			label.Font = Enum.Font.GothamBold
			label.TextSize = 12
			label.TextColor3 = Color3.new(1, 1, 1)
			label.Text = string.format("#%d  %.2fs", i, times[i])
			label.Parent = billboard
			UI.corner(label, 6)
		end
		Theme.apply(theme)
		UI.setTheme(theme)
	end)
	if not ok then
		warn("[Editor] ruta: " .. tostring(err))
	end
	-- Lo dibujado no se selecciona ni se borra: se marca.
	for _, d in ipairs(folder:GetDescendants()) do
		if d:IsA("BasePart") then
			d:SetAttribute("EditorRoute", true)
		end
	end
end

local function rebuildScene()
	if S.scene then
		S.scene:Destroy()
	end
	S.scene = LevelData.buildModel(S.data, "EditorScene")
	S.scene.Parent = workspace
	S.selected = {}
	-- Instancias nuevas: la linea de tiempo las registra en el proximo frame.
	S.stage = nil
	S.stageDirty = true
end

-- La rejilla: unas lineas finas alrededor del cursor, a la altura de la
-- capa, que se mueven con el. Mas honesto que una textura y no cuesta.
local GRID_LINES = 13
local function buildGrid()
	local folder = Instance.new("Folder")
	folder.Name = "EditorGrid"
	folder.Parent = workspace
	S.grid = folder
	S.gridParts = {}
	for i = 1, GRID_LINES * 2 do
		local line = Instance.new("Part")
		line.Anchored = true
		line.CanCollide = false
		line.CastShadow = false
		line.Material = Enum.Material.Neon
		line.Color = Color3.fromRGB(110, 232, 255)
		line.Transparency = 0.7
		line.Parent = folder
		S.gridParts[i] = line
	end
	-- El plano de la capa, muy translucido, para leer la altura.
	local plane = Instance.new("Part")
	plane.Anchored = true
	plane.CanCollide = false
	plane.CastShadow = false
	plane.Material = Enum.Material.SmoothPlastic
	plane.Color = Color3.fromRGB(110, 232, 255)
	plane.Transparency = 0.92
	plane.Size = Vector3.new(GRID_LINES * 2 * 2, 0.05, GRID_LINES * 2 * 2)
	plane.Parent = folder
	S.gridPlane = plane

	-- El marcador de la linea: donde estaria la cabeza en el segundo del cursor.
	local marker = Instance.new("Part")
	marker.Name = "TimeMarker"
	marker.Anchored = true
	marker.CanCollide = false
	marker.CastShadow = false
	marker.Material = Enum.Material.Neon
	marker.Color = (S.theme and S.theme.trail) or Config.colors.trail
	marker.Size = Vector3.new(Config.lineWidth, Config.lineHeight, Config.lineWidth)
	marker.Parent = folder
	local glow = Instance.new("PointLight")
	glow.Brightness = 1.5
	glow.Range = 10
	glow.Color = marker.Color
	glow.Parent = marker
	S.marker = marker
end

----------------------------------------------------------------------
-- Linea de tiempo: el cursor de la cancion, el marcador y la pose del
-- escenario en ese instante
----------------------------------------------------------------------

-- Donde esta la cabeza de la linea (y hacia donde va) en el segundo t,
-- siguiendo la ruta del nivel como la sigue el juego.
local function positionAt(t)
	local segments = S.segments
	if not segments or #segments == 0 then
		return Vector3.new(World.directionFor(1).X * S.speed * t, 0, 0), World.directionFor(1)
	end
	for _, seg in ipairs(segments) do
		if t < seg.endTime then
			return seg.startPos + seg.dir * S.speed * math.max(t - seg.startTime, 0), seg.dir
		end
	end
	local last = segments[#segments]
	local dir = World.directionFor(#segments + 1)
	return S.corners[#segments] + dir * S.speed * (t - last.endTime), dir
end

local function beatSeconds()
	local bpm = tonumber(S.data.meta.bpm)
	return bpm and bpm > 0 and 60 / bpm or nil
end

-- Devuelve el escenario a su pose base. Se llama antes de editar o de
-- derivar datos de las instancias; el proximo frame vuelve a registrar.
local function neutral()
	if S.stage then
		Stage.reset(S.stage)
		S.stage = nil
	end
	S.stageDirty = true
end

-- Coloca el escenario y el marcador en S.time (cada frame).
local function poseScene()
	if S.stageDirty then
		S.stageDirty = false
		S.stage = Stage.attach(S.scene)
	end
	Stage.update(S.stage, S.time, beatSeconds())
	local pos = positionAt(S.time)
	S.marker.CFrame = CFrame.new(pos.X, S.surface + Config.lineHeight / 2, pos.Z)
	-- Las claves de cielo se ven en el editor igual que en el juego; si se
	-- quitan todas, el cielo vuelve al del tema.
	local theme = S.theme or themed(Config.defaultTheme)
	if #S.stage.skyKeys > 0 then
		Stage.sky(S.stage, S.time, theme.fog, theme.ambient)
		S.skyApplied = true
	elseif S.skyApplied then
		S.skyApplied = false
		Theme.apply(theme)
	end
end

--[[
	La niebla del tema esta pensada para la camara del juego, que va pegada
	a la linea: en el editor, que mira desde lejos, lo taparia todo. Con la
	camara libre se aleja (taller) y con "Cam. juego" vuelve la del tema,
	que es la que vera quien juegue.
]]
local function applyFog()
	local Lighting = game:GetService("Lighting")
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if S.gameCam then
		-- Tal cual la deja el tema (Theme.apply pone niebla, luz y cielo).
		Theme.apply(S.theme or themed(Config.defaultTheme))
	else
		Lighting.FogStart = 600
		Lighting.FogEnd = 6000
		if atmosphere then
			atmosphere.Density = 0.08
			atmosphere.Haze = 0
		end
	end
end

-- Donde estaria la cabeza de la linea en t, como la pone el juego.
local function headAt(t)
	local pos = positionAt(t)
	return Vector3.new(pos.X, Config.lineHeight / 2, pos.Z)
end

-- La camara del juego en S.time: las claves de camara mandan sobre los
-- valores base, exactamente como en LineClient.
local function gameCameraCFrame()
	local offset = S.field and Config.fieldCameraOffset or Config.cameraOffset
	local lookAhead, fov = Config.cameraLookAhead, Config.cameraFov
	if S.stage and #S.stage.cameraKeys > 0 then
		offset, lookAhead, fov = Stage.camera(S.stage, S.time, offset, lookAhead, fov)
	end
	local head = headAt(S.time)
	return CFrame.lookAt(head + offset, head + LOOK_DIR * lookAhead), fov
end

local function setTime(t, fromSlider)
	S.time = math.clamp(t, 0, math.max(S.duration or 0, 0.01))
	if S.sound and S.playing then
		S.sound.TimePosition = S.time
		S.playStart, S.playClock = S.time, os.clock()
	end
	if S.onTimeChanged then
		S.onTimeChanged(fromSlider)
	end
end

local function setPlaying(on)
	if on == (S.playing == true) then
		return
	end
	if on and S.time >= (S.duration or 0) - 0.05 then
		setTime(0)
	end
	S.playing = on
	S.playStart, S.playClock = S.time, os.clock()
	if S.sound then
		if on then
			S.sound.TimePosition = S.time
			S.sound:Play()
		else
			S.sound:Pause()
		end
	end
	if S.onTimeChanged then
		S.onTimeChanged()
	end
end

-- El giro anterior (-1) o siguiente (+1) respecto al cursor.
local function jumpCorner(direction)
	local times = S.times or {}
	local target = direction > 0 and (S.duration or 0) or 0
	if direction > 0 then
		for _, t in ipairs(times) do
			if t > S.time + 0.01 then
				target = t
				break
			end
		end
	else
		for _, t in ipairs(times) do
			if t < S.time - 0.01 then
				target = t
			end
		end
	end
	setTime(target)
end

-- Avanza el reloj mientras suena: la cancion manda, el reloj local cubre
-- los frames en que el sonido aun no reporta posicion (o no hay audio).
local function tickClock()
	if not S.playing then
		return
	end
	local t = S.playStart + (os.clock() - S.playClock)
	local sound = S.sound
	if sound and sound.IsPlaying and sound.TimePosition > 0 then
		t = sound.TimePosition
	end
	if t >= (S.duration or 0) then
		S.time = S.duration or 0
		setPlaying(false)
		return
	end
	S.time = t
	if S.onTimeChanged then
		S.onTimeChanged()
	end
end

local function updateGrid(center)
	local step = S.step
	local span = (GRID_LINES - 1) * step
	local cx, cz = snap(center.X, step), snap(center.Z, step)
	local y = S.layer + 0.03
	for i = 1, GRID_LINES do
		local offset = (i - (GRID_LINES + 1) / 2) * step
		local a = S.gridParts[i]
		a.Size = Vector3.new(span, 0.06, 0.06)
		a.CFrame = CFrame.new(cx, y, cz + offset)
		local b = S.gridParts[GRID_LINES + i]
		b.Size = Vector3.new(0.06, 0.06, span)
		b.CFrame = CFrame.new(cx + offset, y, cz)
	end
	S.gridPlane.Size = Vector3.new(span, 0.05, span)
	S.gridPlane.CFrame = CFrame.new(cx, S.layer + 0.01, cz)
end

----------------------------------------------------------------------
-- Camara libre
----------------------------------------------------------------------

--[[
	La interfaz tapa franjas de la pantalla (la barra de arriba, y abajo la
	linea de tiempo con el dock). El centro OPTICO no es el centro de la
	pantalla, sino el del hueco que queda: la camara se desplaza hacia
	arriba lo que haga falta para que lo que miras caiga en ese hueco y no
	detras del dock.
]]
local function blockedPixels()
	local top = MARGIN * 2 + TOP_H
	local bottom = S.dockHidden and (MARGIN + TIMELINE_H + 6) or (MARGIN + DOCK_H + 6 + TIMELINE_H)
	return top, bottom
end

local function cameraCFrame()
	local c = S.cam
	local offset = Vector3.new(
		math.cos(c.pitch) * math.sin(c.yaw),
		math.sin(c.pitch),
		math.cos(c.pitch) * math.cos(c.yaw)
	) * c.distance
	local cf = CFrame.lookAt(c.target + offset, c.target)
	-- Cuantos studs mide un pixel a esta distancia, con este campo de vision.
	local height = camera.ViewportSize.Y
	local top, bottom = blockedPixels()
	local studsPerPixel = (2 * c.distance * math.tan(math.rad(camera.FieldOfView / 2))) / math.max(height, 1)
	local shift = ((bottom - top) / 2) * studsPerPixel
	return cf + cf.UpVector * shift
end

local function focusOn(position)
	S.cam.target = position
end

-- Encuadra todo el nivel: el centro de la ruta, y la distancia justa para
-- que quepa de largo en el hueco visible.
local function frameLevel()
	local corners = S.corners
	if not corners or not corners[1] then
		return
	end
	-- PathBuilder numera las esquinas desde 1; la ruta empieza en el origen.
	local min, max = Vector3.zero, Vector3.zero
	for _, p in ipairs(corners) do
		min = Vector3.new(math.min(min.X, p.X), 0, math.min(min.Z, p.Z))
		max = Vector3.new(math.max(max.X, p.X), 0, math.max(max.Z, p.Z))
	end
	S.cam.target = (min + max) / 2 + Vector3.new(0, S.surface or 0, 0)
	-- Para que algo de tamano `span` quepa de alto con este campo de vision
	-- hace falta span/2 / tan(fov/2); y como la interfaz tapa parte de la
	-- pantalla, se divide por la fraccion que queda libre.
	local span = math.max((max - min).Magnitude, 20)
	local top, bottom = blockedPixels()
	local free = math.max(camera.ViewportSize.Y - top - bottom, 60) / math.max(camera.ViewportSize.Y, 1)
	local fit = (span / 2) / math.tan(math.rad(camera.FieldOfView / 2))
	S.cam.distance = math.clamp(fit / math.max(free, 0.25), 20, MAX_ZOOM)
end

----------------------------------------------------------------------
-- Raycast: donde apunta el mouse
----------------------------------------------------------------------

local function mouseRay()
	local pos = UserInputService:GetMouseLocation()
	return camera:ViewportPointToRay(pos.X, pos.Y)
end

-- Punto sobre el plano de la capa, y la pieza (del escenario) bajo el
-- mouse si la hay.
local function pick()
	local ray = mouseRay()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { S.scene }
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 3000, params)

	local planeY = S.layer
	local t = (planeY - ray.Origin.Y) / ray.Direction.Y
	local onPlane = nil
	if ray.Direction.Y ~= 0 and t > 0 then
		onPlane = ray.Origin + ray.Direction * t
	end
	return onPlane, hit
end

----------------------------------------------------------------------
-- Objetos: la unidad de seleccion es una parte suelta o un Model (grupo)
----------------------------------------------------------------------

local function objectOf(instance)
	local obj = instance
	while obj and obj.Parent ~= S.scene do
		obj = obj.Parent
	end
	return obj
end

local function partsOf(obj)
	if obj:IsA("BasePart") then
		return { obj }
	end
	local list = {}
	for _, d in ipairs(obj:GetDescendants()) do
		if d:IsA("BasePart") then
			table.insert(list, d)
		end
	end
	return list
end

local function pivotOf(obj)
	return obj:IsA("Model") and obj:GetPivot() or obj.CFrame
end

local function setPivot(obj, cf)
	if obj:IsA("Model") then
		obj:PivotTo(cf)
	else
		obj.CFrame = cf
	end
end

----------------------------------------------------------------------
-- Seleccion
----------------------------------------------------------------------

local function refreshHighlights()
	for obj, box in pairs(S.boxes) do
		if not S.selected[obj] or not obj.Parent then
			box:Destroy()
			S.boxes[obj] = nil
		end
	end
	for obj in pairs(S.selected) do
		if obj.Parent and not S.boxes[obj] then
			local box = Instance.new("SelectionBox")
			box.LineThickness = 0.06
			box.Color3 = Color3.fromRGB(110, 232, 255)
			box.SurfaceTransparency = 0.85
			box.SurfaceColor3 = Color3.fromRGB(110, 232, 255)
			box.Adornee = obj
			box.Parent = S.grid
			S.boxes[obj] = box
		end
	end
	if S.onSelectionChanged then
		S.onSelectionChanged()
	end
end

local function selectedList()
	local list = {}
	for obj in pairs(S.selected) do
		if obj.Parent then
			table.insert(list, obj)
		end
	end
	return list
end

local function selectObject(obj, add)
	if not add then
		S.selected = {}
	end
	if obj then
		S.selected[obj] = true
	end
	refreshHighlights()
end

local function clearSelection()
	S.selected = {}
	refreshHighlights()
end

-- Todo lo que pertenece al grupo n (los objetos de arriba del escenario).
local function selectGroup(n)
	S.selected = {}
	for _, obj in ipairs(S.scene:GetChildren()) do
		if obj:GetAttribute("Group") == n then
			S.selected[obj] = true
		end
	end
	refreshHighlights()
end

----------------------------------------------------------------------
-- Historial (deshacer / rehacer): fotos de los datos
----------------------------------------------------------------------

-- Siempre desde la pose base: lo animado por la linea de tiempo no se guarda.
local function serialize()
	neutral()
	return LevelData.objectsFromModel(S.scene)
end

local function snapshot()
	table.insert(S.undo, serialize())
	if #S.undo > 60 then
		table.remove(S.undo, 1)
	end
	S.redo = {}
	S.dirty = true
end

local function restore(objects)
	S.data.objects = objects
	rebuildScene()
	refreshHighlights()
end

local function undo()
	if #S.undo == 0 then
		return
	end
	table.insert(S.redo, serialize())
	restore(table.remove(S.undo))
	S.dirty = true
end

local function redo()
	if #S.redo == 0 then
		return
	end
	table.insert(S.undo, serialize())
	restore(table.remove(S.redo))
	S.dirty = true
end

----------------------------------------------------------------------
-- Acciones
----------------------------------------------------------------------

-- Donde se apoya lo que se coloca: encima de la pieza que hay bajo el
-- mouse (si su cara mira hacia arriba) o en la capa.
local function baseAt(onPlane, hit)
	if hit and hit.Normal.Y > 0.7 then
		return Vector3.new(hit.Position.X, hit.Position.Y, hit.Position.Z)
	end
	return onPlane
end

local function placePiece(at)
	local piece = S.piece
	if not piece then
		return
	end
	snapshot()
	local x, z = snap(at.X, S.step), snap(at.Z, S.step)
	local y = at.Y
	local yaw = CFrame.Angles(0, math.rad(S.yaw), 0)
	local placed

	if piece.shape then
		local size = piece.size
		local part
		if piece.shape == "Wedge" then
			part = Instance.new("WedgePart")
		else
			part = Instance.new("Part")
			part.Shape = Enum.PartType[piece.shape]
		end
		part.Name = piece.label
		part.Anchored = true
		part.CanCollide = false
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Size = size
		local tilt = piece.tilt and PathBuilder.DIAMOND_TILT or CFrame.new()
		part.CFrame = CFrame.new(x, y + size.Y / 2 + (piece.tilt and 0.4 or 0), z) * yaw * tilt
		part.Color = S.color
		part.Material = Enum.Material[piece.material or S.material]
		if piece.floor then
			part:SetAttribute("Floor", true)
		end
		if piece.solid then
			part:SetAttribute("Solid", true)
		end
		if piece.key then
			-- Una clave nace en el segundo del cursor con los valores que el
			-- juego usa por defecto: cambiarla es ajustar a partir de ahi.
			part.Transparency = 0.35
			part.CanQuery = true
			part:SetAttribute("At", math.floor(S.time * 100 + 0.5) / 100)
			local theme = S.theme or themed(Config.defaultTheme)
			if piece.key == "Trigger" then
				-- Apunta al ultimo grupo usado; la animacion se elige en Editar.
				part.Color = theme.trail or Config.colors.trail
				part:SetAttribute("Target", S.group or 1)
			elseif piece.key == "CameraKey" then
				part:SetAttribute(piece.key, true)
				part:SetAttribute("Blend", 1.5)
				part.Color = theme.corner or Config.colors.corner
				local level = LevelData.toLevel(S.data, S.id)
				part:SetAttribute("Offset", World.isField(level) and Config.fieldCameraOffset or Config.cameraOffset)
				part:SetAttribute("LookAhead", Config.cameraLookAhead)
				part:SetAttribute("Fov", Config.cameraFov)
			else
				part:SetAttribute(piece.key, true)
				part:SetAttribute("Blend", 1.5)
				part.Color = theme.fog
				part:SetAttribute("Fog", theme.fog)
				part:SetAttribute("Ambient", theme.ambient)
			end
		end
		part.Parent = S.scene
		placed = part
	elseif piece.build then
		-- Un prop de varias partes: se construye en su sitio con el tema de
		-- su mundo (o el del nivel) y una semilla propia, y se gira entero.
		local model = Instance.new("Model")
		model.Name = piece.label
		local theme = (piece.world and themed(piece.world)) or S.theme or themed(Config.defaultTheme)
		local seed = math.floor(x * 7 + z * 13 + S.layer * 3) + #S.scene:GetChildren()
		piece.build(model, Vector3.new(x, y, z), Random.new(seed), theme)
		model.WorldPivot = CFrame.new(x, y, z)
		model:PivotTo(CFrame.new(x, y, z) * yaw)
		model.Parent = S.scene
		placed = model
	elseif piece.prefab then
		-- Por referencia (ver LevelData.clonePrefab): el pivote esta en la
		-- base, asi que apoyarlo es ponerlo en la altura elegida.
		local clone = LevelData.clonePrefab(piece.prefab.Name)
		if clone then
			clone:PivotTo(CFrame.new(x, y, z) * yaw)
			clone.Parent = S.scene
			placed = clone
		end
	end
	if placed then
		selectObject(placed, false)
	end
end

local function deleteSelection()
	local list = selectedList()
	if #list == 0 then
		return
	end
	snapshot()
	for _, obj in ipairs(list) do
		obj:Destroy()
	end
	S.selected = {}
	refreshHighlights()
end

local function moveSelection(delta)
	local list = selectedList()
	if #list == 0 then
		return
	end
	snapshot()
	for _, obj in ipairs(list) do
		setPivot(obj, pivotOf(obj) + delta)
	end
end

local function rotateSelection(axis, degrees)
	local list = selectedList()
	if #list == 0 then
		return
	end
	snapshot()
	local rotation = axis == "y" and CFrame.Angles(0, math.rad(degrees), 0) or CFrame.Angles(math.rad(degrees), 0, 0)
	for _, obj in ipairs(list) do
		local pivot = pivotOf(obj)
		setPivot(obj, CFrame.new(pivot.Position) * rotation * (pivot - pivot.Position))
	end
end

local function scaleSelection(axis, delta)
	local list = selectedList()
	if #list == 0 then
		return
	end
	snapshot()
	for _, obj in ipairs(list) do
		if obj:IsA("BasePart") then
			local s = obj.Size
			local nx = axis == "x" and math.max(s.X + delta, 0.2) or s.X
			local ny = axis == "y" and math.max(s.Y + delta, 0.2) or s.Y
			local nz = axis == "z" and math.max(s.Z + delta, 0.2) or s.Z
			-- Crece hacia arriba en Y (la base se queda en su sitio).
			local lift = axis == "y" and (ny - s.Y) / 2 or 0
			obj.Size = Vector3.new(nx, ny, nz)
			obj.CFrame = obj.CFrame * CFrame.new(0, lift, 0)
		end
	end
end

local function paintSelection(color, material)
	local list = selectedList()
	if #list == 0 then
		return
	end
	snapshot()
	for _, obj in ipairs(list) do
		for _, part in ipairs(partsOf(obj)) do
			if color then
				part.Color = color
			end
			if material then
				part.Material = Enum.Material[material]
			end
		end
	end
end

----------------------------------------------------------------------
-- Animar: los atributos de Stage sobre los objetos elegidos. Van en el
-- objeto entero (la parte suelta o el Model), que es lo que Stage anima.
----------------------------------------------------------------------

local function setAnimation(animId)
	local list = selectedList()
	if #list == 0 then
		return
	end
	snapshot()
	for _, obj in ipairs(list) do
		if animId then
			obj:SetAttribute("Anim", animId)
			-- Sin instante propio, ocurre donde esta el cursor: pones el
			-- cursor en el momento y eliges la animacion.
			if obj:GetAttribute("At") == nil then
				obj:SetAttribute("At", math.floor(S.time * 100 + 0.5) / 100)
			end
		else
			for _, name in ipairs(ANIM_ATTRS) do
				obj:SetAttribute(name, nil)
			end
		end
	end
	if S.onSelectionChanged then
		S.onSelectionChanged()
	end
end

local function setAnimAttr(name, value)
	local list = selectedList()
	if #list == 0 then
		return
	end
	snapshot()
	for _, obj in ipairs(list) do
		obj:SetAttribute(name, value)
	end
	if S.onSelectionChanged then
		S.onSelectionChanged()
	end
end

local function copySelection()
	local list = selectedList()
	if #list == 0 then
		return
	end
	neutral()
	local holder = Instance.new("Model")
	for _, obj in ipairs(list) do
		obj:Clone().Parent = holder
	end
	S.clipboard = LevelData.objectsFromModel(holder)
	holder:Destroy()
end

local function paste()
	if not S.clipboard or #S.clipboard == 0 then
		return
	end
	snapshot()
	local built = LevelData.buildModel({ objects = S.clipboard }, "Paste")
	S.selected = {}
	for _, obj in ipairs(built:GetChildren()) do
		setPivot(obj, pivotOf(obj) + Vector3.new(S.step, 0, S.step))
		obj.Parent = S.scene
		S.selected[obj] = true
	end
	built:Destroy()
	refreshHighlights()
end

----------------------------------------------------------------------
-- Guardar y probar
----------------------------------------------------------------------

local function collectData()
	local data = deepCopy(S.data)
	data.objects = serialize()
	data.meta.updated = os.time()
	return data
end

local function save(status)
	local data = collectData()
	local ok, result = pcall(function()
		return S.ctx.remotes.save:InvokeServer(S.id, data)
	end)
	if ok and typeof(result) == "table" and result.ok then
		S.id = result.id
		S.data = data
		S.dirty = false
		if status then
			status("Guardado.", "success")
		end
		return true
	end
	if status then
		status((ok and typeof(result) == "table" and result.error) or "No se pudo guardar.", "danger")
	end
	return false
end

----------------------------------------------------------------------
-- Interfaz
----------------------------------------------------------------------

--[[
	La interfaz (organizacion de Geometry Dash, acabado de Dancing Line):

	  +--------------------------------------------------------------+
	  | Deshacer Rehacer        [nombre]      Guardar Probar Aqui Salir|  barra superior
	  +------+---------------------------------------------+----------+
	  |Constr|                                             | Copiar   |
	  |Editar|              (el mundo)                     | Pegar    |  columnas
	  |Borrar|                                             | Duplicar |
	  |------|                                             | Borrar   |
	  |Rejill|                                             | Soltar   |
	  |Capa  |   [> |< >| 0.00 s ====o======= ir a  Cam ]  |          |  linea de tiempo
	  |Paisaj|   [ pestanas ...................... info  ] |          |  dock: pestanas
	  |      |   [ fichas / paginas de la pestana         ] |          |  dock: contenido
	  +------+---------------------------------------------+----------+

	Todo vive en la tabla `ui` (limite de 200 locales por funcion). Las
	medidas (TOP_H, COL_W, DOCK_H, TIMELINE_H, MARGIN) estan arriba, con
	las constantes: la camara las necesita para encuadrar en el hueco.
]]
local function buildUI()
	local gui = Instance.new("ScreenGui")
	gui.Name = "DancingLineEditor"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 20
	gui.Parent = player:WaitForChild("PlayerGui")
	S.gui = gui
	local ui: { [string]: any } = {}
	S.ui = ui

	-- El rectangulo de la seleccion por barrido.
	ui.marquee = Instance.new("Frame")
	ui.marquee.Name = "Marquee"
	ui.marquee.BackgroundColor3 = Color3.fromRGB(110, 232, 255)
	ui.marquee.BackgroundTransparency = 0.8
	ui.marquee.BorderSizePixel = 0
	ui.marquee.Visible = false
	ui.marquee.ZIndex = 5
	ui.marquee.Parent = gui
	UI.stroke(ui.marquee, Color3.fromRGB(110, 232, 255), 1.5, 0.2)

	------------------------------------------------------------------
	-- Piezas de interfaz reutilizadas (fichas, columnas, filas)
	------------------------------------------------------------------

	-- Un contenedor transparente con lista (vertical u horizontal).
	local function box(parent, order, size, horizontal, gap)
		local f = Instance.new("Frame")
		f.BackgroundTransparency = 1
		f.Size = size
		f.LayoutOrder = order or 0
		f.Parent = parent
		UI.list(f, gap or 4, horizontal)
		return f
	end

	-- Una ficha (boton de rejilla), como las de GD: texto corto, fondo suave.
	local function tile(parent, text, order, onClick, role)
		return UI.button(parent, { text = text, size = 12, order = order, role = role or "choice", radius = 10, onClick = onClick })
	end

	-- Una rejilla de fichas de `columns` columnas y `rows` filas.
	local function grid(parent, order, columns, rows, cellH, width)
		local f = Instance.new("Frame")
		f.BackgroundTransparency = 1
		f.Size = UDim2.new(width and 0 or 1, width or 0, 0, rows * cellH + (rows - 1) * 4)
		f.LayoutOrder = order
		f.Parent = parent
		local layout = Instance.new("UIGridLayout")
		layout.CellSize = UDim2.new(1 / columns, -4, 0, cellH)
		layout.CellPadding = UDim2.new(0, 4, 0, 4)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = f
		return f
	end

	-- Una columna del dock: lista vertical de ancho fijo con titulo.
	local function column(parent, order, width, title)
		local c = box(parent, order, UDim2.new(0, width, 1, 0), false, 4)
		if title then
			UI.text(c, { text = title, size = 11, tone = "inkDim", order = 0, height = 14, align = "Left" })
		end
		return c
	end

	-- Fila "etiqueta + caja numerica + boton opcional". Los numeros
	-- aceptan coma; Group/Target son enteros (0 quita).
	local function numberRow(parent, order, label, attr, extraLabel, extra)
		local row = box(parent, order, UDim2.new(1, 0, 0, 26), true, 4)
		UI.text(row, { text = label, size = 11, tone = "inkDim", order = 1, width = UDim2.new(0, 60, 1, 0), align = "Left" })
		local input = UI.textBox(row, { name = attr, width = UDim2.new(0, 58, 1, 0), size = 12, radius = 8, placeholder = "0" })
		input.LayoutOrder = 2
		input.FocusLost:Connect(function()
			local v = parseNumber(input.Text)
			if v and (attr == "Group" or attr == "Target") then
				v = math.clamp(math.floor(v), 0, 9999)
				if v > 0 then
					S.group = v
				end
				if #selectedList() > 0 then
					setAnimAttr(attr, v > 0 and v or nil)
				end
			elseif v then
				setAnimAttr(attr, v)
			elseif S.onSelectionChanged then
				S.onSelectionChanged()
			end
		end)
		if extra then
			UI.button(row, { text = extraLabel, size = 11, order = 3, width = UDim2.new(1, -126, 1, 0), radius = 8, onClick = extra })
		end
		return row, input
	end

	local function rgb(c)
		if typeof(c) ~= "Color3" then
			return "tema"
		end
		return string.format("%d, %d, %d", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
	end

	------------------------------------------------------------------
	-- Barra superior
	------------------------------------------------------------------
	ui.top = UI.panel(gui, {
		name = "Top", size = UDim2.new(1, -MARGIN * 2, 0, TOP_H), position = UDim2.new(0.5, 0, 0, MARGIN),
		anchor = Vector2.new(0.5, 0), padding = 5, paddingX = 8, radius = 12,
	})
	-- Los botones de Roblox (menu, chat, microfono) viven arriba a la
	-- izquierda y el editor ignora el inset: lo nuestro empieza despues de
	-- ellos para que no quede nada debajo.
	local robloxBar = game:GetService("GuiService"):GetGuiInset().Y > 0 and 200 or 0
	local topLeft = box(ui.top, 1, UDim2.new(0, 190, 1, 0), true, 5)
	topLeft.Position = UDim2.new(0, robloxBar, 0, 0)
	topLeft.Position = UDim2.new(0, 0, 0, 0)
	local topRight = box(ui.top, 2, UDim2.new(0, 330, 1, 0), true, 5)
	topRight.AnchorPoint = Vector2.new(1, 0)
	topRight.Position = UDim2.new(1, 0, 0, 0)
	UI.button(topLeft, { text = "Deshacer", size = 12, order = 1, width = UDim2.new(0, 90, 1, 0), radius = 9, onClick = undo })
	UI.button(topLeft, { text = "Rehacer", size = 12, order = 2, width = UDim2.new(0, 90, 1, 0), radius = 9, onClick = redo })

	ui.nameBox = UI.textBox(ui.top, { name = "Name", text = S.data.meta.name, width = UDim2.new(0, 220, 1, 0), size = 14, radius = 9 })
	ui.nameBox.AnchorPoint = Vector2.new(0.5, 0)
	ui.nameBox.Position = UDim2.new(0.5, 0, 0, 0)
	ui.nameBox.TextXAlignment = Enum.TextXAlignment.Center
	ui.nameBox.FocusLost:Connect(function()
		if #ui.nameBox.Text > 0 then
			S.data.meta.name = ui.nameBox.Text:sub(1, LevelData.MAX_NAME)
			S.dirty = true
		end
	end)

	ui.status = UI.text(gui, {
		size = 12, font = UI.font.bold, tone = "inkSoft", align = "Left",
		position = UDim2.new(0, MARGIN + COL_W + 12, 0, MARGIN + TOP_H + 4), width = UDim2.new(0, 600, 0, 18),
	})
	ui.status.TextStrokeTransparency = 0.7
	local function status(text, tone)
		ui.status.Text = text or ""
		UI.bind(ui.status, function(p) ui.status.TextColor3 = p[tone or "inkSoft"] end)
	end
	S.status = status

	UI.button(topRight, { text = "Guardar", size = 12, order = 1, width = UDim2.new(0, 78, 1, 0), radius = 9, role = "primary", onClick = function() save(status) end })
	UI.button(topRight, { text = "Probar", size = 12, order = 2, width = UDim2.new(0, 66, 1, 0), radius = 9, onClick = function()
		if save(status) then
			S.ctx.onPlay(S.id, S.data)
		end
	end })
	-- Probar desde el segundo del cursor: la linea arranca ahi y no cuenta.
	UI.button(topRight, { text = "Probar aquí", size = 12, order = 3, width = UDim2.new(0, 92, 1, 0), radius = 9, onClick = function()
		if save(status) then
			S.ctx.onPlay(S.id, S.data, S.time)
		end
	end })
	UI.button(topRight, { text = "Salir", size = 12, order = 4, width = UDim2.new(0, 60, 1, 0), radius = 9, role = "ghost", onClick = function()
		if S.dirty then
			if S.exitArmed then
				S.ctx.onExit()
			else
				S.exitArmed = true
				status("Hay cambios sin guardar: Guardar, o Salir otra vez para descartar.", "danger")
				task.delay(5, function() if S then S.exitArmed = false end end)
			end
		else
			S.ctx.onExit()
		end
	end })

	------------------------------------------------------------------
	-- Columna izquierda: modos y vista
	------------------------------------------------------------------
	ui.left = UI.panel(gui, {
		name = "Left", size = UDim2.new(0, COL_W, 1, -(MARGIN * 3 + TOP_H)), position = UDim2.new(0, MARGIN, 0, MARGIN * 2 + TOP_H),
		anchor = Vector2.new(0, 0), padding = 8, paddingX = 8, radius = 12,
	})
	UI.list(ui.left, 6)
	ui.modeButtons = {}
	for i, mode in ipairs({ { "build", "Construir" }, { "edit", "Editar" }, { "delete", "Borrar" } }) do
		ui.modeButtons[mode[1]] = UI.button(ui.left, {
			text = mode[2], size = 13, order = i, height = 36, role = "choice", radius = 10,
			onClick = function() S.setMode(mode[1]) end,
		})
	end
	ui.hint = UI.text(ui.left, { size = 11, tone = "inkDim", order = 4, height = 72, wrap = true, align = "Left" })
	ui.hint.TextYAlignment = Enum.TextYAlignment.Top
	ui.hint.LineHeight = 1.25
	UI.text(ui.left, { text = "Vista", size = 11, tone = "inkDim", order = 5, height = 14, align = "Left" })
	ui.stepButton = UI.button(ui.left, { text = "Rejilla 2", size = 12, order = 6, height = 28, radius = 9, onClick = function()
		local i = table.find(GRID_STEPS, S.step) or 3
		S.step = GRID_STEPS[(i % #GRID_STEPS) + 1]
		ui.stepButton.Text = "Rejilla " .. tostring(S.step)
	end })
	local layerRow = box(ui.left, 7, UDim2.new(1, 0, 0, 28), true, 4)
	UI.button(layerRow, { text = "▼", size = 12, order = 1, width = UDim2.new(0, 26, 1, 0), radius = 9, onClick = function()
		S.layer -= S.step
		ui.layerLabel.Text = "Capa " .. tostring(S.layer)
	end })
	ui.layerLabel = UI.text(layerRow, { text = "Capa 0", size = 11, order = 2, width = UDim2.new(1, -60, 1, 0) })
	UI.button(layerRow, { text = "▲", size = 12, order = 3, width = UDim2.new(0, 26, 1, 0), radius = 9, onClick = function()
		S.layer += S.step
		ui.layerLabel.Text = "Capa " .. tostring(S.layer)
	end })
	ui.sceneryButton = UI.button(ui.left, { text = "Paisaje", size = 12, order = 8, height = 28, radius = 9, role = "choice", onClick = function()
		S.showScenery = not S.showScenery
		UI.setActive(ui.sceneryButton, S.showScenery)
		buildRoute()
	end })
	UI.setActive(ui.sceneryButton, S.showScenery)

	------------------------------------------------------------------
	-- Columna derecha: acciones sobre la seleccion
	------------------------------------------------------------------
	ui.right = UI.panel(gui, {
		name = "Right", size = UDim2.new(0, COL_W, 1, -(MARGIN * 3 + TOP_H)), position = UDim2.new(1, -MARGIN, 0, MARGIN * 2 + TOP_H),
		anchor = Vector2.new(1, 0), padding = 8, paddingX = 8, radius = 12,
	})
	UI.list(ui.right, 6)
	UI.text(ui.right, { text = "Selección", size = 11, tone = "inkDim", order = 0, height = 14, align = "Left" })
	for i, action in ipairs({
		{ "Copiar", copySelection },
		{ "Pegar", paste },
		{ "Duplicar", function() copySelection() paste() end },
		{ "Borrar", deleteSelection },
		{ "Soltar", clearSelection },
		{ "Centrar (F)", function()
			local list = selectedList()
			if #list > 0 then focusOn(pivotOf(list[1]).Position) end
		end },
		{ "Ver todo (G)", frameLevel },
	}) do
		UI.button(ui.right, { text = action[1], size = 12, order = i, height = 30, radius = 9, onClick = action[2] })
	end
	ui.selectionLabel = UI.text(ui.right, { size = 10, tone = "inkDim", order = 20, height = 60, wrap = true, align = "Left" })
	ui.selectionLabel.TextYAlignment = Enum.TextYAlignment.Top

	--[[
		Copias de seguridad: cada guardado aparta la version anterior en el
		servidor. Aqui se listan y se abre una; abrirla no pisa nada, carga
		esa version en el editor y decides tu si la guardas.
	]]
	UI.button(ui.right, { text = "Copias…", size = 12, order = 21, height = 30, radius = 9, onClick = function()
		S.showBackups()
	end })

	ui.backups = UI.panel(gui, {
		name = "Backups", size = UDim2.new(0, 360, 0, 260), position = UDim2.new(0.5, 0, 0.5, 0),
		anchor = Vector2.new(0.5, 0.5), padding = 12, paddingX = 14, radius = 14, visible = false,
	})
	UI.list(ui.backups, 8)
	UI.text(ui.backups, { text = "Copias de seguridad", size = 15, font = UI.font.bold, order = 1, height = 22 })
	UI.text(ui.backups, {
		text = "Cada vez que guardas, la versión anterior se aparta aquí. Abrir una no borra nada: la carga y decides si la guardas.",
		size = 11, tone = "inkDim", order = 2, height = 46, wrap = true,
	})
	ui.backupList = Instance.new("ScrollingFrame")
	ui.backupList.BackgroundTransparency = 1
	ui.backupList.BorderSizePixel = 0
	ui.backupList.Size = UDim2.new(1, 0, 1, -110)
	ui.backupList.CanvasSize = UDim2.new()
	ui.backupList.AutomaticCanvasSize = Enum.AutomaticSize.Y
	ui.backupList.ScrollBarThickness = 4
	ui.backupList.LayoutOrder = 3
	ui.backupList.Parent = ui.backups
	UI.list(ui.backupList, 4)
	UI.button(ui.backups, { text = "Cerrar", size = 12, order = 4, height = 30, radius = 9, onClick = function()
		ui.backups.Visible = false
	end })

	S.showBackups = function()
		ui.backups.Visible = true
		for _, c in ipairs(ui.backupList:GetChildren()) do
			if not c:IsA("UIListLayout") then
				c:Destroy()
			end
		end
		UI.text(ui.backupList, { text = "Buscando…", size = 11, tone = "inkDim", height = 20, align = "Left" })
		task.spawn(function()
			local ok, copies = pcall(function()
				return S.ctx.remotes.history:InvokeServer(S.id)
			end)
			if not S or not ui.backups.Visible then
				return
			end
			for _, c in ipairs(ui.backupList:GetChildren()) do
				if not c:IsA("UIListLayout") then
					c:Destroy()
				end
			end
			if not ok or typeof(copies) ~= "table" or #copies == 0 then
				UI.text(ui.backupList, {
					text = "Todavía no hay copias: se crean al guardar sobre un nivel ya guardado.",
					size = 11, tone = "inkDim", height = 40, wrap = true, align = "Left",
				})
				return
			end
			for i, copy in ipairs(copies) do
				local row = box(ui.backupList, i, UDim2.new(1, 0, 0, 30), true, 6)
				UI.text(row, {
					text = string.format("%s · %d piezas", os.date("%d/%m %H:%M", copy.at or 0), copy.objects or 0),
					size = 11, order = 1, width = UDim2.new(1, -86, 1, 0), align = "Left",
				})
				UI.button(row, { text = "Abrir", size = 11, order = 2, width = UDim2.new(0, 80, 1, 0), radius = 8, onClick = function()
					local gotOk, data = pcall(function()
						return S.ctx.remotes.restore:InvokeServer(S.id, copy.slot)
					end)
					if not gotOk or typeof(data) ~= "table" then
						S.status("No se pudo abrir esa copia.", "danger")
						return
					end
					-- Se abre como un cambio mas: deshacer vuelve a lo de antes.
					snapshot()
					S.data.objects = data.objects or {}
					S.data.turns = data.turns or S.data.turns
					rebuildScene()
					refreshHighlights()
					S.dirty = true
					ui.backups.Visible = false
					S.status("Copia abierta. Guarda si quieres quedarte con ella (Ctrl+Z la descarta).", "success")
				end })
			end
		end)
	end

	------------------------------------------------------------------
	-- Dock inferior: pestanas + contenido de la pestana
	------------------------------------------------------------------
	local dockW = UDim2.new(1, -(MARGIN * 4 + COL_W * 2), 0, DOCK_H)
	ui.dock = UI.panel(gui, {
		name = "Dock", size = dockW, position = UDim2.new(0.5, 0, 1, -MARGIN),
		anchor = Vector2.new(0.5, 1), padding = 6, paddingX = 10, radius = 12,
	})
	UI.list(ui.dock, 6)
	ui.tabs = box(ui.dock, 1, UDim2.new(1, 0, 0, 26), true, 4)
	ui.pageHolder = box(ui.dock, 2, UDim2.new(1, 0, 1, -32), false, 0)
	ui.tabButtons = {}
	ui.pages = {}

	-- Una pagina del dock: una fila de columnas.
	local function page(name)
		local p = box(ui.pageHolder, 0, UDim2.new(1, 0, 1, 0), true, 14)
		p.Name = name
		p.Visible = false
		ui.pages[name] = p
		return p
	end

	local function showPage(name)
		S.page = name
		-- Se recuerda por modo, para volver a la misma pestana.
		if name:sub(1, 4) == "cat:" then
			S.category = name:sub(5)
		elseif name ~= "delete" then
			S.editPage = name
		end
		for id, b in pairs(ui.tabButtons) do
			UI.setActive(b, id == name)
		end
		for id, p in pairs(ui.pages) do
			p.Visible = id == name
		end
	end
	S.showPage = showPage

	-- Las pestanas cambian con el modo: categorias al construir, paneles al editar.
	local function setTabs(list)
		for _, b in pairs(ui.tabButtons) do
			b:Destroy()
		end
		ui.tabButtons = {}
		for i, tab in ipairs(list) do
			ui.tabButtons[tab[1]] = UI.button(ui.tabs, {
				text = tab[2], size = 11, order = i, width = UDim2.new(0, tab[3] or 92, 1, 0), role = "tab", radius = 8,
				onClick = function() showPage(tab[1]) end,
			})
		end
	end

	---------------- Paginas de CONSTRUIR: una por categoria ----------------
	ui.pieceButtons = {}
	local function setPiece(piece)
		S.piece = piece
		for id, b in pairs(ui.pieceButtons) do
			UI.setActive(b, id == piece.id)
		end
	end
	S.setPiece = setPiece

	local buildTabs = {}
	for _, category in ipairs(CATEGORIES) do
		local p = page("cat:" .. category.id)
		local items = category.dynamic and prefabItems() or category.items
		local scroll = Instance.new("ScrollingFrame")
		scroll.BackgroundTransparency = 1
		scroll.BorderSizePixel = 0
		scroll.Size = UDim2.new(1, 0, 1, 0)
		scroll.CanvasSize = UDim2.new()
		scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		scroll.ScrollBarThickness = 4
		scroll.ScrollingDirection = Enum.ScrollingDirection.Y
		scroll.Parent = p
		UI.bind(scroll, function(pal) scroll.ScrollBarImageColor3 = pal.accent end)
		local layout = Instance.new("UIGridLayout")
		layout.CellSize = UDim2.new(1 / 6, -4, 0, 30)
		layout.CellPadding = UDim2.new(0, 4, 0, 4)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = scroll
		if #items == 0 then
			UI.text(p, { text = "Sin prefabs. Guárdalos desde el plugin de Studio (Ruta → Guardar selección como prefab).", size = 11, tone = "inkDim", wrap = true })
		end
		for i, piece in ipairs(items) do
			piece.world = piece.world or category.world
			ui.pieceButtons[piece.id] = tile(scroll, piece.label, i, function() setPiece(piece) end)
		end
		table.insert(buildTabs, { "cat:" .. category.id, category.label, category.tabWidth })
	end

	---------------- Paginas de EDITAR ----------------
	-- Transformar: mover, rotar, tamano.
	local pt = page("transform")
	local moveCol = column(pt, 1, 200, "Mover (un paso de rejilla)")
	local moveGrid = grid(moveCol, 1, 3, 2, 30)
	for i, m in ipairs({
		{ "−X", Vector3.new(-1, 0, 0) }, { "▲ subir", Vector3.new(0, 1, 0) }, { "+X", Vector3.new(1, 0, 0) },
		{ "−Z", Vector3.new(0, 0, -1) }, { "▼ bajar", Vector3.new(0, -1, 0) }, { "+Z", Vector3.new(0, 0, 1) },
	}) do
		tile(moveGrid, m[1], i, function() moveSelection(m[2] * S.step) end, "soft")
	end
	local rotCol = column(pt, 2, 150, "Rotar")
	local rotGrid = grid(rotCol, 1, 2, 2, 30)
	tile(rotGrid, "↻ 90°", 1, function() rotateSelection("y", 90) end, "soft")
	tile(rotGrid, "↻ 15°", 2, function() rotateSelection("y", 15) end, "soft")
	tile(rotGrid, "↺ 15°", 3, function() rotateSelection("y", -15) end, "soft")
	tile(rotGrid, "Volcar", 4, function() rotateSelection("x", 90) end, "soft")
	local sizeCol = column(pt, 3, 230, "Tamaño (un paso de rejilla)")
	local sizeGrid = grid(sizeCol, 1, 3, 2, 30)
	for i, s in ipairs({
		{ "ancho +", "x", 1 }, { "alto +", "y", 1 }, { "largo +", "z", 1 },
		{ "ancho −", "x", -1 }, { "alto −", "y", -1 }, { "largo −", "z", -1 },
	}) do
		tile(sizeGrid, s[1], i, function() scaleSelection(s[2], s[3] * S.step) end, "soft")
	end
	local judgeCol = column(pt, 4, 150, "Para el juez")
	local function toggleAttr(name)
		local list = selectedList()
		if #list == 0 then return end
		snapshot()
		local first = list[1]:IsA("BasePart") and list[1] or partsOf(list[1])[1]
		local value = not (first and first:GetAttribute(name) == true)
		for _, obj in ipairs(list) do
			for _, part in ipairs(partsOf(obj)) do
				part:SetAttribute(name, value or nil)
			end
		end
		if S.onSelectionChanged then S.onSelectionChanged() end
	end
	ui.solidButton = UI.button(judgeCol, { text = "Sólido (mata)", size = 12, order = 1, height = 30, radius = 10, role = "choice", onClick = function() toggleAttr("Solid") end })
	ui.floorButton = UI.button(judgeCol, { text = "Suelo (se pisa)", size = 12, order = 2, height = 30, radius = 10, role = "choice", onClick = function() toggleAttr("Floor") end })

	-- Animar: que hace con la musica (piezas y triggers).
	local pa = page("anim")
	local animCol = column(pa, 1, 330, "Animación con la música")
	ui.animLabel = animCol:FindFirstChildOfClass("TextLabel")
	local animGrid = grid(animCol, 1, 5, 2, 26)
	ui.animButtons = {}
	for i, anim in ipairs(ANIMS) do
		ui.animButtons[anim.id or "none"] = tile(animGrid, anim.label, i, function() setAnimation(anim.id) end)
	end
	ui.animInfo = UI.text(animCol, { size = 11, tone = "inkDim", order = 2, height = 16, align = "Left" })
	local whenCol = column(pa, 2, 230, "Cuándo")
	ui.atRow, ui.atBox = numberRow(whenCol, 1, "Segundo", "At", "Usar el cursor", function()
		setAnimAttr("At", math.floor(S.time * 100 + 0.5) / 100)
	end)
	ui.durationRow, ui.durationBox = numberRow(whenCol, 2, "Dura (s)", "Duration", "Ver", function()
		local first = selectedList()[1]
		local at = first and tonumber(first:GetAttribute("At")) or S.time
		setTime(math.max(at - 1, 0))
		setPlaying(true)
	end)
	ui.easingRow = box(whenCol, 3, UDim2.new(1, 0, 0, 26), true, 4)
	UI.text(ui.easingRow, { text = "Suaviza", size = 11, tone = "inkDim", order = 1, width = UDim2.new(0, 60, 1, 0), align = "Left" })
	ui.easingButton = UI.button(ui.easingRow, { text = "suave al final", size = 11, order = 2, width = UDim2.new(1, -64, 1, 0), radius = 8, onClick = function()
		local first = selectedList()[1]
		local current = first and first:GetAttribute("Easing") or "out"
		local index = 1
		for i, e in ipairs(EASINGS) do
			if e[1] == current then index = i end
		end
		setAnimAttr("Easing", EASINGS[(index % #EASINGS) + 1][1])
	end })
	local extraCol = column(pa, 3, 230, "Detalles")
	ui.extraLabel = extraCol:FindFirstChildOfClass("TextLabel")
	ui.fromLabel = UI.text(extraCol, { text = "Llega desde (desliza)", size = 11, tone = "inkDim", order = 1, height = 14, align = "Left" })
	ui.fromRow = grid(extraCol, 2, 6, 1, 26)
	for i, choice in ipairs({
		{ "−X", Vector3.new(-1, 0, 0) }, { "+X", Vector3.new(1, 0, 0) },
		{ "−Z", Vector3.new(0, 0, -1) }, { "+Z", Vector3.new(0, 0, 1) },
		{ "arriba", Vector3.new(0, 1, 0) }, { "abajo", Vector3.new(0, -1, 0) },
	}) do
		tile(ui.fromRow, choice[1], i, function() setAnimAttr("From", choice[2] * SLIDE_DISTANCE) end, "soft")
	end
	ui.speedRow, ui.speedBox = numberRow(extraCol, 3, "Velocidad", "Speed")
	ui.amplitudeRow, ui.amplitudeBox = numberRow(extraCol, 4, "Amplitud", "Amplitude")

	-- Grupo y trigger.
	local pg = page("group")
	local groupCol = column(pg, 1, 260, "Grupo de la selección")
	ui.groupLabel = groupCol:FindFirstChildOfClass("TextLabel")
	ui.groupRow, ui.groupBox = numberRow(groupCol, 1, "Grupo nº", "Group", "Elegir el grupo", function()
		local n = parseNumber(ui.groupBox.Text)
		if n and n > 0 then
			S.group = math.floor(n)
			selectGroup(math.floor(n))
		end
	end)
	UI.text(groupCol, { text = "Un número (1..9999). Las piezas del mismo grupo se eligen juntas y reciben los triggers que apunten a él.", size = 10, tone = "inkDim", order = 2, height = 40, wrap = true, align = "Left" })
	local triggerCol = column(pg, 2, 300, "Trigger")
	ui.targetRow, ui.targetBox = numberRow(triggerCol, 1, "Grupo →", "Target")
	ui.keyLabel = UI.text(triggerCol, { size = 11, tone = "inkDim", order = 2, height = 30, wrap = true, align = "Left" })
	UI.text(triggerCol, { text = "Coloca un Trigger (categoría Marcadores) en el segundo del cursor; en Animar eliges qué hace con su grupo.", size = 10, tone = "inkDim", order = 3, height = 40, wrap = true, align = "Left" })

	-- Clave de camara / cielo.
	local pk = page("key")
	local keyCol = column(pk, 1, 200, "Clave")
	ui.keyInfo = UI.text(keyCol, { size = 11, tone = "inkDim", order = 1, height = 30, wrap = true, align = "Left" })
	ui.blendRow, ui.blendBox = numberRow(keyCol, 2, "Fundido", "Blend")
	local camCol = column(pk, 2, 210, "Cámara")
	ui.camLabel = camCol:FindFirstChildOfClass("TextLabel")
	ui.lookRow, ui.lookBox = numberRow(camCol, 1, "Mira", "LookAhead")
	ui.fovRow, ui.fovBox = numberRow(camCol, 2, "Ángulo", "Fov")
	ui.offsetInfo = UI.text(camCol, { size = 10, tone = "inkDim", order = 3, height = 14, align = "Left" })
	local camCol2 = column(pk, 3, 220, "Dónde está la cámara")
	ui.camLabel2 = camCol2:FindFirstChildOfClass("TextLabel")
	local function nudgeOffset(fn)
		local first = selectedList()[1]
		local offset = first and first:GetAttribute("Offset")
		if typeof(offset) ~= "Vector3" then
			offset = S.field and Config.fieldCameraOffset or Config.cameraOffset
		end
		setAnimAttr("Offset", fn(offset))
	end
	ui.offsetRow1 = UI.button(camCol2, { text = "Tomar de la vista del editor", size = 11, order = 1, height = 26, radius = 8, onClick = function()
		local first = selectedList()[1]
		if not first or S.gameCam then
			return
		end
		local at = tonumber(first:GetAttribute("At")) or S.time
		setAnimAttr("Offset", camera.CFrame.Position - headAt(at))
	end })
	ui.offsetRow2 = grid(camCol2, 2, 4, 1, 26)
	for i, nudge in ipairs({
		{ "alta", function(o) return o + Vector3.new(0, 4, 0) end },
		{ "baja", function(o) return Vector3.new(o.X, math.max(o.Y - 4, 2), o.Z) end },
		{ "lejos", function(o) return Vector3.new(o.X * 1.15, o.Y, o.Z * 1.15) end },
		{ "cerca", function(o) return Vector3.new(o.X * 0.87, o.Y, o.Z * 0.87) end },
	}) do
		tile(ui.offsetRow2, nudge[1], i, function() nudgeOffset(nudge[2]) end, "soft")
	end
	local skyCol = column(pk, 4, 200, "Cielo")
	ui.skyLabel = skyCol:FindFirstChildOfClass("TextLabel")
	ui.skyRow = grid(skyCol, 1, 2, 1, 26)
	tile(ui.skyRow, "Fondo = color", 1, function() setAnimAttr("Fog", S.color) end, "soft")
	tile(ui.skyRow, "Luz = color", 2, function() setAnimAttr("Ambient", S.color) end, "soft")
	ui.skyInfo = UI.text(skyCol, { size = 10, tone = "inkDim", order = 2, height = 14, align = "Left" })

	-- Estilo: color y material (aplica a lo nuevo y, en Editar, a la seleccion).
	local ps = page("style")
	local colorCol = column(ps, 1, 300, "Color")
	local swatches = grid(colorCol, 1, 12, 2, 20)
	local colors = {}
	local t = S.theme or themed(Config.defaultTheme)
	for _, key in ipairs({ "ground", "path", "pathAlt", "edge", "trail", "corner", "fog" }) do
		if t[key] then
			table.insert(colors, t[key])
		end
	end
	for _, c in ipairs({
		Color3.fromRGB(242, 244, 248), Color3.fromRGB(216, 222, 232), Color3.fromRGB(120, 130, 150), Color3.fromRGB(40, 44, 60),
		Color3.fromRGB(240, 82, 66), Color3.fromRGB(255, 150, 80), Color3.fromRGB(255, 208, 96), Color3.fromRGB(122, 196, 92),
		Color3.fromRGB(70, 205, 190), Color3.fromRGB(90, 160, 255), Color3.fromRGB(160, 120, 240), Color3.fromRGB(255, 120, 150),
		Color3.fromRGB(122, 82, 52), Color3.fromRGB(196, 142, 90), Color3.fromRGB(28, 26, 52), Color3.fromRGB(64, 42, 78),
		Color3.fromRGB(255, 255, 255),
	}) do
		table.insert(colors, c)
	end
	local function setColor(color)
		S.color = color
		ui.colorBox.Text = rgb(color)
		ui.colorPreview.BackgroundColor3 = color
		if S.mode == "edit" then
			paintSelection(color, nil)
		end
	end
	for i, color in ipairs(colors) do
		local b = Instance.new("TextButton")
		b.Text = ""
		b.BorderSizePixel = 0
		b.BackgroundColor3 = color
		b.LayoutOrder = i
		b.Parent = swatches
		UI.corner(b, 5)
		b.MouseButton1Click:Connect(function() setColor(color) end)
	end
	local colorRow = box(colorCol, 2, UDim2.new(1, 0, 0, 26), true, 4)
	ui.colorPreview = Instance.new("Frame")
	ui.colorPreview.BorderSizePixel = 0
	ui.colorPreview.Size = UDim2.new(0, 26, 1, 0)
	ui.colorPreview.LayoutOrder = 1
	ui.colorPreview.BackgroundColor3 = S.color
	ui.colorPreview.Parent = colorRow
	UI.corner(ui.colorPreview, 8)
	ui.colorBox = UI.textBox(colorRow, { name = "Color", text = rgb(S.color), width = UDim2.new(0, 120, 1, 0), size = 12, radius = 8, placeholder = "r, g, b" })
	ui.colorBox.LayoutOrder = 2
	ui.colorBox.FocusLost:Connect(function()
		local r, g, b = ui.colorBox.Text:match("(%d+)%D+(%d+)%D+(%d+)")
		if r then
			setColor(Color3.fromRGB(math.clamp(tonumber(r) or 0, 0, 255), math.clamp(tonumber(g) or 0, 0, 255), math.clamp(tonumber(b) or 0, 0, 255)))
		end
	end)
	local materialCol = column(ps, 2, 330, "Material")
	local materialGrid = grid(materialCol, 1, 5, 2, 26)
	ui.materialButtons = {}
	local function setMaterial(name)
		S.material = name
		for id, b in pairs(ui.materialButtons) do
			UI.setActive(b, id == name)
		end
		if S.mode == "edit" then
			paintSelection(nil, name)
		end
	end
	for i, name in ipairs(MATERIALS) do
		ui.materialButtons[name] = tile(materialGrid, name, i, function() setMaterial(name) end)
	end
	local editTabs = {
		{ "transform", "Transformar", 96 }, { "anim", "Animar", 72 }, { "group", "Grupo y trigger", 108 },
		{ "key", "Cámara y cielo", 104 }, { "style", "Color y material", 112 },
	}

	-- Borrar: solo una explicacion.
	local pd = page("delete")
	UI.text(pd, { text = "Clic sobre una pieza para borrarla. Con Editar puedes elegir varias y pulsar Borrar (o Supr).", size = 12, tone = "inkDim", wrap = true, width = UDim2.new(1, 0, 1, 0), align = "Left" })

	------------------------------------------------------------------
	-- Modo
	------------------------------------------------------------------
	local function setMode(mode)
		S.mode = mode
		for id, b in pairs(ui.modeButtons) do
			UI.setActive(b, id == mode)
		end
		ui.hint.Text = mode == "build" and "Clic en el suelo coloca la pieza elegida. Q/E la giran. Shift+clic elige."
			or mode == "edit" and "Clic elige (Shift suma, arrastre en vacío barre). Flechas mueven, R rota, Supr borra."
			or "Clic sobre una pieza para borrarla."
		if mode == "build" then
			setTabs(buildTabs)
			local pageId = "cat:" .. (S.category or CATEGORIES[1].id)
			showPage(ui.pages[pageId] and pageId or buildTabs[1][1])
		elseif mode == "edit" then
			setTabs(editTabs)
			showPage(ui.pages[S.editPage or "transform"] and (S.editPage or "transform") or "transform")
		else
			setTabs({})
			showPage("delete")
		end
	end
	S.setMode = setMode

	------------------------------------------------------------------
	-- Linea de tiempo (sobre el dock)
	------------------------------------------------------------------
	ui.timeline = UI.panel(gui, {
		name = "Timeline", size = UDim2.new(1, -(MARGIN * 4 + COL_W * 2), 0, TIMELINE_H), position = UDim2.new(0.5, 0, 1, -(MARGIN + DOCK_H + 6)),
		anchor = Vector2.new(0.5, 1), padding = 4, paddingX = 8, radius = 12,
	})
	UI.list(ui.timeline, 6, true)
	ui.playButton = UI.button(ui.timeline, { text = "▶", size = 13, order = 1, width = UDim2.new(0, 36, 1, 0), radius = 9, role = "primary", onClick = function()
		setPlaying(not S.playing)
	end })
	UI.button(ui.timeline, { text = "|◀", size = 11, order = 2, width = UDim2.new(0, 30, 1, 0), radius = 9, onClick = function() jumpCorner(-1) end })
	UI.button(ui.timeline, { text = "▶|", size = 11, order = 3, width = UDim2.new(0, 30, 1, 0), radius = 9, onClick = function() jumpCorner(1) end })
	ui.timeLabel = UI.text(ui.timeline, { text = "0.00 s", size = 12, font = UI.font.bold, order = 4, width = UDim2.new(0, 110, 1, 0), align = "Left" })
	ui.timeSlider = UI.slider(ui.timeline, { value = 0, onChange = function(rel)
		setTime(rel * (S.duration or 0), true)
	end })
	-- El ancho que queda tras los botones fijos y sus separaciones: si se
	-- añade uno nuevo hay que descontarlo aqui, o el ultimo se sale del
	-- panel y queda debajo de la columna derecha (no se puede pulsar).
	ui.timeSlider.frame.Size = UDim2.new(1, -(36 + 30 + 30 + 110 + 60 + 88 + 30 + 6 * 7), 1, 0)
	ui.timeSlider.frame.LayoutOrder = 5
	-- Dos marcas sobre la pista: donde empieza y termina lo seleccionado.
	local track = ui.timeSlider.frame:FindFirstChild("Track")
	local function mark(name)
		local m = Instance.new("Frame")
		m.Name = name
		m.AnchorPoint = Vector2.new(0.5, 0.5)
		m.Size = UDim2.new(0, 4, 0, 16)
		m.Position = UDim2.new(0, 0, 0.5, 0)
		m.BorderSizePixel = 0
		m.Visible = false
		m.ZIndex = 3
		m.Parent = track
		UI.corner(m, 2)
		UI.bind(m, function(p) m.BackgroundColor3 = p.ink end)
		return m
	end
	local startMark, endMark = mark("AnimStart"), mark("AnimEnd")
	ui.updateAnimMarks = function(startAt, endAt)
		local duration = math.max(S.duration or 0, 0.01)
		startMark.Visible = startAt ~= nil
		endMark.Visible = endAt ~= nil
		if startAt then
			startMark.Position = UDim2.new(math.clamp(startAt / duration, 0, 1), 0, 0.5, 0)
		end
		if endAt then
			endMark.Position = UDim2.new(math.clamp(endAt / duration, 0, 1), 0, 0.5, 0)
		end
	end
	ui.timeBox = UI.textBox(ui.timeline, { name = "GoTo", width = UDim2.new(0, 60, 1, 0), size = 11, radius = 9, placeholder = "ir a s" })
	ui.timeBox.LayoutOrder = 6
	ui.timeBox.FocusLost:Connect(function()
		local v = parseNumber(ui.timeBox.Text)
		if v then
			setTime(v)
		end
		ui.timeBox.Text = ""
	end)
	ui.gameCamButton = UI.button(ui.timeline, { text = "Cám. juego", size = 11, order = 7, width = UDim2.new(0, 88, 1, 0), radius = 9, role = "choice", onClick = function()
		S.gameCam = not S.gameCam
		UI.setActive(ui.gameCamButton, S.gameCam)
		applyFog()
		if not S.gameCam then
			camera.FieldOfView = 60
			S.cam.target = headAt(S.time)
		end
	end })
	UI.setActive(ui.gameCamButton, S.gameCam == true)
	-- Plegar el dock: en pantallas bajas el catalogo se come el mundo.
	ui.dockButton = UI.button(ui.timeline, { text = "▼", size = 12, order = 8, width = UDim2.new(0, 30, 1, 0), radius = 9, onClick = function()
		S.dockHidden = not S.dockHidden
		ui.dock.Visible = not S.dockHidden
		ui.dockButton.Text = S.dockHidden and "▲" or "▼"
		ui.timeline.Position = S.dockHidden and UDim2.new(0.5, 0, 1, -MARGIN) or UDim2.new(0.5, 0, 1, -(MARGIN + DOCK_H + 6))
	end })

	S.onTimeChanged = function(fromSlider)
		ui.timeLabel.Text = string.format("%.2f / %.1f s", S.time, S.duration or 0)
		if not fromSlider then
			ui.timeSlider:Set((S.duration or 0) > 0 and S.time / S.duration or 0)
		end
		ui.playButton.Text = S.playing and "❚❚" or "▶"
	end

	------------------------------------------------------------------
	-- Que se ve cuando cambia la seleccion
	------------------------------------------------------------------
	S.onSelectionChanged = function()
		local list = selectedList()
		local first = list[1]
		local kind = first and ((first:GetAttribute("CameraKey") == true and "camera")
			or (first:GetAttribute("SkyKey") == true and "sky")
			or (first:GetAttribute("Target") ~= nil and "trigger")) or nil
		local isKey = kind == "camera" or kind == "sky"
		local anim = (first and not isKey) and first:GetAttribute("Anim") or nil
		local animated = anim ~= nil
		local continuous = anim == "spin" or anim == "pulse" or anim == "bob"
		local at = first and tonumber(first:GetAttribute("At")) or 0
		local duration = first and tonumber(first:GetAttribute("Duration")) or 0.6
		local blend = first and tonumber(first:GetAttribute("Blend")) or 1.5

		-- Animar.
		ui.animLabel.Text = kind == "trigger" and "Qué hace el trigger con su grupo" or "Animación con la música"
		for id, b in pairs(ui.animButtons) do
			UI.setActive(b, (anim or "none") == id)
		end
		ui.atRow.Visible = animated or kind ~= nil
		ui.durationRow.Visible = animated and not continuous
		ui.easingRow.Visible = animated and not continuous
		ui.fromLabel.Visible = anim == "slide"
		ui.fromRow.Visible = anim == "slide"
		ui.speedRow.Visible = anim == "spin" or anim == "bob"
		ui.amplitudeRow.Visible = anim == "bob"
		ui.animInfo.Visible = animated
		ui.extraLabel.Visible = anim == "slide" or anim == "spin" or anim == "bob"
		-- Grupo y trigger.
		ui.groupRow.Visible = kind == nil
		ui.targetRow.Visible = kind == "trigger"
		ui.keyLabel.Visible = kind == "trigger"
		-- Clave.
		ui.blendRow.Visible = isKey
		ui.camLabel.Visible = kind == "camera"
		ui.lookRow.Visible = kind == "camera"
		ui.fovRow.Visible = kind == "camera"
		ui.offsetInfo.Visible = kind == "camera"
		ui.camLabel2.Visible = kind == "camera"
		ui.offsetRow1.Visible = kind == "camera"
		ui.offsetRow2.Visible = kind == "camera"
		ui.skyLabel.Visible = kind == "sky"
		ui.skyRow.Visible = kind == "sky"
		ui.skyInfo.Visible = kind == "sky"
		ui.keyInfo.Text = isKey and "" or "Elige una clave de cámara o de cielo (categoría Marcadores) para ajustarla aquí."

		-- Las cajas ensenan lo que Stage va a usar, con sus valores por defecto.
		if first then
			ui.atBox.Text = tostring(at)
			ui.durationBox.Text = tostring(duration)
			ui.blendBox.Text = tostring(blend)
			ui.speedBox.Text = tostring(first:GetAttribute("Speed") or 1)
			ui.amplitudeBox.Text = tostring(first:GetAttribute("Amplitude") or 1)
			ui.lookBox.Text = tostring(first:GetAttribute("LookAhead") or Config.cameraLookAhead)
			ui.fovBox.Text = tostring(first:GetAttribute("Fov") or Config.cameraFov)
			ui.groupBox.Text = tostring(first:GetAttribute("Group") or "")
			ui.targetBox.Text = tostring(first:GetAttribute("Target") or "")
			local easing = first:GetAttribute("Easing") or "out"
			for _, e in ipairs(EASINGS) do
				if e[1] == easing then ui.easingButton.Text = e[2] end
			end
		end
		local startAt, endAt = nil, nil
		if kind == "trigger" then
			local target = tonumber(first:GetAttribute("Target")) or 0
			local members = 0
			for _, obj in ipairs(S.scene:GetChildren()) do
				if obj:GetAttribute("Group") == target then
					members += 1
				end
			end
			ui.keyLabel.Text = string.format("Apunta al grupo %d (%d pieza%s)%s", target, members, members == 1 and "" or "s",
				animated and "" or " · elige en Animar qué hace")
		end
		if animated then
			startAt, endAt = at, (not continuous) and at + duration or nil
			ui.animInfo.Text = continuous and string.format("Desde el segundo %.2f de la canción", at)
				or string.format("Empieza en %.2f s · termina en %.2f s", at, at + duration)
		elseif kind == "camera" then
			startAt, endAt = at, at + blend
			ui.keyInfo.Text = string.format("Cámara · cambia en %.2f s, fundido %.1f s", at, blend)
			local offset = first:GetAttribute("Offset")
			ui.offsetInfo.Text = typeof(offset) == "Vector3"
				and string.format("A %.0f, %.0f, %.0f de la línea", offset.X, offset.Y, offset.Z)
				or "Donde la pone el juego"
		elseif kind == "sky" then
			startAt, endAt = at, at + blend
			ui.keyInfo.Text = string.format("Cielo · cambia en %.2f s, fundido %.1f s", at, blend)
			ui.skyInfo.Text = string.format("Fondo %s · luz %s", rgb(first:GetAttribute("Fog")), rgb(first:GetAttribute("Ambient")))
		end
		if ui.updateAnimMarks then
			ui.updateAnimMarks(startAt, endAt)
		end

		-- La pestana que toca: una clave se ajusta en "Cámara y cielo".
		if S.mode == "edit" and isKey and S.page ~= "key" then
			showPage("key")
		elseif S.mode == "edit" and not isKey and S.page == "key" and first then
			showPage(kind == "trigger" and "anim" or "transform")
		end

		if #list == 0 then
			ui.selectionLabel.Text = "Nada seleccionado"
			UI.setActive(ui.solidButton, false)
			UI.setActive(ui.floorButton, false)
			return
		end
		local part = first:IsA("BasePart") and first or partsOf(first)[1]
		local solid = part and part:GetAttribute("Solid") == true
		local floor = part and part:GetAttribute("Floor") == true
		UI.setActive(ui.solidButton, solid)
		UI.setActive(ui.floorButton, floor)
		local flags = {}
		if solid then table.insert(flags, "sólido") end
		if floor then table.insert(flags, "suelo") end
		if anim then table.insert(flags, "animado") end
		local size = part and string.format("%.1f × %.1f × %.1f", part.Size.X, part.Size.Y, part.Size.Z) or ""
		ui.selectionLabel.Text = string.format("%d elegido(s)\n%s\n%s\n%s", #list, first.Name, size, table.concat(flags, ", "))
	end

	-- Lo que se ve arranca de lo que se recuerda (al volver de probar).
	ui.stepButton.Text = "Rejilla " .. tostring(S.step)
	ui.layerLabel.Text = "Capa " .. tostring(S.layer)
	setMaterial(S.material)
	if S.piece and ui.pieceButtons[S.piece.id] then
		UI.setActive(ui.pieceButtons[S.piece.id], true)
	elseif not S.piece then
		setPiece(CATEGORIES[1].items[1])
	end
	setMode(S.mode or "build")
	S.onTimeChanged()
	S.onSelectionChanged()
end

----------------------------------------------------------------------
-- Fantasma y actualizacion por frame
----------------------------------------------------------------------

local function ensureGhost()
	local piece = S.piece
	if not piece then
		if S.ghost then S.ghost.Transparency = 1 end
		return
	end
	-- Las piezas de varias partes se anuncian con una caja de su tamano.
	local shape = piece.shape or "Block"
	if not S.ghost or S.ghostShape ~= shape then
		if S.ghost then S.ghost:Destroy() end
		local g
		if shape == "Wedge" then
			g = Instance.new("WedgePart")
		else
			g = Instance.new("Part")
			g.Shape = Enum.PartType[shape]
		end
		g.Anchored = true
		g.CanCollide = false
		g.CastShadow = false
		g.Material = Enum.Material.Neon
		g.Transparency = 0.6
		g.Parent = S.grid
		S.ghost = g
		S.ghostShape = piece.shape
	end
	S.ghost.Size = piece.size
	S.ghost.Color = S.color
end

local function step()
	if not S then return end
	-- Camara: teclado para desplazar.
	local dt = 1 / 60
	local c = S.cam
	local forward = Vector3.new(math.sin(c.yaw), 0, math.cos(c.yaw))
	local right = Vector3.new(forward.Z, 0, -forward.X)
	local speed = c.distance * 0.9 * dt
	if not S.typing then
		-- Shift acelera; I/O suben y bajan la camara (el punto que mira).
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift) then
			speed *= 3
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then c.target -= forward * speed end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then c.target += forward * speed end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then c.target -= right * speed end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then c.target += right * speed end
		if UserInputService:IsKeyDown(Enum.KeyCode.I) then c.target += Vector3.new(0, speed, 0) end
		if UserInputService:IsKeyDown(Enum.KeyCode.O) then c.target -= Vector3.new(0, speed, 0) end
	end
	-- La linea de tiempo: el reloj avanza si suena, y el escenario y el
	-- marcador se colocan en ese instante.
	tickClock()
	poseScene()

	if S.gameCam then
		-- Ver lo que vera el jugador en este segundo.
		local goal, fov = gameCameraCFrame()
		camera.FieldOfView = fov
		camera.CFrame = camera.CFrame:Lerp(goal, 0.35)
	else
		camera.CFrame = camera.CFrame:Lerp(cameraCFrame(), 0.35)
	end

	local onPlane, hit = pick()
	local overUI = S.overUI
	if onPlane then
		updateGrid(onPlane)
	end
	local base = baseAt(onPlane, hit)
	if S.mode == "build" and base and not overUI and S.piece then
		ensureGhost()
		local size = S.piece.size
		S.ghost.CFrame = CFrame.new(snap(base.X, S.step), base.Y + size.Y / 2, snap(base.Z, S.step)) * CFrame.Angles(0, math.rad(S.yaw), 0)
		S.ghost.Transparency = 0.6
	elseif S.ghost then
		S.ghost.Transparency = 1
	end
	S.hover = hit and objectOf(hit.Instance) or nil

	-- Seleccion por barrido: el rectangulo sigue al mouse.
	if S.marquee then
		local now = UserInputService:GetMouseLocation()
		local a, b = S.marquee.start, now
		local x0, y0 = math.min(a.X, b.X), math.min(a.Y, b.Y)
		S.ui.marquee.Position = UDim2.new(0, x0, 0, y0)
		S.ui.marquee.Size = UDim2.new(0, math.abs(a.X - b.X), 0, math.abs(a.Y - b.Y))
		S.ui.marquee.Visible = (a - b).Magnitude > 6
	end
end

-- Cierra el barrido: selecciona lo que cae dentro del rectangulo (por el
-- punto del pivote en pantalla). Un barrido diminuto es un clic en vacio.
local function finishMarquee(add)
	local m = S.marquee
	S.marquee = nil
	S.ui.marquee.Visible = false
	if not m then
		return
	end
	local a, b = m.start, UserInputService:GetMouseLocation()
	if (a - b).Magnitude <= 6 then
		if not add then
			clearSelection()
		end
		return
	end
	local x0, x1 = math.min(a.X, b.X), math.max(a.X, b.X)
	local y0, y1 = math.min(a.Y, b.Y), math.max(a.Y, b.Y)
	if not add then
		S.selected = {}
	end
	for _, obj in ipairs(S.scene:GetChildren()) do
		local point, onScreen = camera:WorldToViewportPoint(pivotOf(obj).Position)
		if onScreen and point.X >= x0 and point.X <= x1 and point.Y >= y0 and point.Y <= y1 then
			S.selected[obj] = true
		end
	end
	refreshHighlights()
end

----------------------------------------------------------------------
-- Input
----------------------------------------------------------------------

local function isOverUI()
	local pos = UserInputService:GetMouseLocation()
	local objects = player.PlayerGui:GetGuiObjectsAtPosition(pos.X, pos.Y - 0)
	for _, obj in ipairs(objects) do
		if obj:IsDescendantOf(S.gui) and obj.Visible then
			return true
		end
	end
	return false
end

local function onInputBegan(input, processed)
	if not S then return end
	S.typing = UserInputService:GetFocusedTextBox() ~= nil
	S.overUI = isOverUI()

	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		S.orbiting = true
		S.lastMouse = UserInputService:GetMouseLocation()
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton3 then
		S.panning = true
		S.lastMouse = UserInputService:GetMouseLocation()
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		if S.overUI or processed then
			return
		end
		local onPlane, hit = pick()
		local shift = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
		if S.mode == "build" then
			if hit and shift then
				selectObject(objectOf(hit.Instance), false)
			else
				local base = baseAt(onPlane, hit)
				if base then
					placePiece(base)
				end
			end
		elseif S.mode == "edit" then
			if hit then
				local obj = objectOf(hit.Instance)
				if shift and S.selected[obj] then
					S.selected[obj] = nil
					refreshHighlights()
				else
					selectObject(obj, shift)
				end
			else
				-- En vacio empieza un barrido; al soltar se decide si fue
				-- un clic (soltar la seleccion) o un rectangulo.
				S.marquee = { start = UserInputService:GetMouseLocation(), add = shift }
			end
		elseif S.mode == "delete" then
			if hit then
				snapshot()
				objectOf(hit.Instance):Destroy()
				refreshHighlights()
			end
		end
		return
	end

	if S.typing or processed then
		return
	end
	local ctrl = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
	local key = input.KeyCode
	if ctrl and key == Enum.KeyCode.Z then undo()
	elseif ctrl and key == Enum.KeyCode.Y then redo()
	elseif ctrl and key == Enum.KeyCode.C then copySelection()
	elseif ctrl and key == Enum.KeyCode.V then paste()
	elseif ctrl and key == Enum.KeyCode.S then save(S.status)
	elseif key == Enum.KeyCode.Delete or key == Enum.KeyCode.Backspace then deleteSelection()
	elseif key == Enum.KeyCode.Escape then clearSelection()
	elseif key == Enum.KeyCode.Q then
		if S.mode == "build" then S.yaw = (S.yaw + 90) % 360 else S.cam.yaw += math.rad(45) end
	elseif key == Enum.KeyCode.E then
		if S.mode == "build" then S.yaw = (S.yaw - 90) % 360 else S.cam.yaw -= math.rad(45) end
	elseif key == Enum.KeyCode.R then rotateSelection("y", 90)
	elseif key == Enum.KeyCode.T then rotateSelection("x", 90)
	elseif key == Enum.KeyCode.F then
		local list = selectedList()
		if #list > 0 then focusOn(pivotOf(list[1]).Position) end
	elseif key == Enum.KeyCode.Left then moveSelection(Vector3.new(-S.step, 0, 0))
	elseif key == Enum.KeyCode.Right then moveSelection(Vector3.new(S.step, 0, 0))
	elseif key == Enum.KeyCode.Up then moveSelection(Vector3.new(0, 0, -S.step))
	elseif key == Enum.KeyCode.Down then moveSelection(Vector3.new(0, 0, S.step))
	elseif key == Enum.KeyCode.PageUp then moveSelection(Vector3.new(0, S.step, 0))
	elseif key == Enum.KeyCode.PageDown then moveSelection(Vector3.new(0, -S.step, 0))
	elseif key == Enum.KeyCode.One then S.setMode("build")
	elseif key == Enum.KeyCode.Two then S.setMode("edit")
	elseif key == Enum.KeyCode.Three then S.setMode("delete")
	elseif key == Enum.KeyCode.G then frameLevel()
	elseif key == Enum.KeyCode.H then
		-- Tab no sirve: Roblox lo reserva para su propia interfaz.
		if S.ui.dockButton then
			S.ui.dockButton.Text = S.dockHidden and "▼" or "▲"
		end
		S.dockHidden = not S.dockHidden
		S.ui.dock.Visible = not S.dockHidden
		S.ui.timeline.Position = S.dockHidden and UDim2.new(0.5, 0, 1, -MARGIN) or UDim2.new(0.5, 0, 1, -(MARGIN + DOCK_H + 6))
	elseif key == Enum.KeyCode.Space then setPlaying(not S.playing)
	elseif key == Enum.KeyCode.Comma then jumpCorner(-1)
	elseif key == Enum.KeyCode.Period then jumpCorner(1)
	end
end

local function onInputChanged(input)
	if not S then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement then
		S.overUI = isOverUI()
		if S.orbiting or S.panning then
			local now = UserInputService:GetMouseLocation()
			local delta = now - (S.lastMouse or now)
			S.lastMouse = now
			if S.orbiting then
				S.cam.yaw -= delta.X * 0.006
				S.cam.pitch = math.clamp(S.cam.pitch + delta.Y * 0.005, math.rad(8), math.rad(85))
			else
				local c = S.cam
				local forward = Vector3.new(math.sin(c.yaw), 0, math.cos(c.yaw))
				local right = Vector3.new(forward.Z, 0, -forward.X)
				local k = c.distance * 0.0016
				c.target += right * (-delta.X * k) + forward * (delta.Y * k)
			end
		end
	elseif input.UserInputType == Enum.UserInputType.MouseWheel then
		S.cam.distance = math.clamp(S.cam.distance * (input.Position.Z > 0 and 0.85 or 1.18), 8, MAX_ZOOM)
	end
end

local function onInputEnded(input)
	if not S then return end
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		S.orbiting = false
	elseif input.UserInputType == Enum.UserInputType.MouseButton3 then
		S.panning = false
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 and S.marquee then
		finishMarquee(S.marquee.add)
	end
end

----------------------------------------------------------------------
-- Abrir y cerrar
----------------------------------------------------------------------

--[[
	ctx: { id, data, remotes = { save }, onExit(), onPlay(id, data),
	       view = lo que devolvio Editor.view() al cerrar, para volver al
	       mismo sitio (camara, capa, rejilla, pieza, modo) despues de probar }
]]
function Editor.start(ctx)
	if S then
		Editor.stop()
	end
	local view = ctx.view or {}
	S = {
		ctx = ctx,
		id = ctx.id,
		data = deepCopy(ctx.data),
		mode = view.mode or "build",
		step = view.step or 2,
		layer = view.layer or 0,
		yaw = view.yaw or 0,
		color = view.color or Color3.fromRGB(242, 244, 248),
		material = view.material or "SmoothPlastic",
		piece = nil,
		selected = {},
		boxes = {},
		undo = {},
		redo = {},
		clipboard = view.clipboard,
		dirty = false,
		showScenery = view.showScenery ~= false,
		cam = view.cam and deepCopy(view.cam) or { target = Vector3.new(20, 0, 20), yaw = math.rad(225), pitch = math.rad(40), distance = 70 },
		connections = {},
		time = view.time or 0,
		playing = false,
		stageDirty = true,
	}
	if view.pieceId then
		S.piece = findItem(view.pieceId)
	end
	S.category = view.category
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = 60

	-- La cancion del nivel, para la linea de tiempo (si el nivel tiene).
	local audioId = S.data.meta.audioId
	if typeof(audioId) == "string" and audioId ~= "" then
		local sound = Instance.new("Sound")
		sound.Name = "EditorMusic"
		sound.SoundId = audioId
		sound.Volume = Config.musicVolume
		sound.Parent = workspace
		S.sound = sound
	end

	buildRoute()
	rebuildScene()
	buildGrid()
	buildUI()
	setTime(S.time)
	applyFog()
	-- Sin vista guardada, se abre viendo el nivel entero: nadie quiere
	-- empezar mirando un descampado.
	if not view.cam then
		frameLevel()
	end

	-- Todo lo que corre por evento va envuelto: un fallo en un frame no
	-- puede dejar la herramienta muerta sin decir nada.
	table.insert(S.connections, RunService.RenderStepped:Connect(guard("el dibujado", step)))
	table.insert(S.connections, UserInputService.InputBegan:Connect(guard("una acción", onInputBegan)))
	table.insert(S.connections, UserInputService.InputChanged:Connect(guard("el ratón", onInputChanged)))
	table.insert(S.connections, UserInputService.InputEnded:Connect(guard("soltar el ratón", onInputEnded)))

	-- Autoguardado cada dos minutos si hay cambios.
	table.insert(S.connections, task.spawn(function()
		while S do
			task.wait(120)
			if S and S.dirty then
				save(S.status)
			end
		end
	end))
end

function Editor.stop()
	if not S then
		return
	end
	for _, c in ipairs(S.connections) do
		if typeof(c) == "RBXScriptConnection" then
			c:Disconnect()
		elseif typeof(c) == "thread" then
			pcall(task.cancel, c)
		end
	end
	if S.sound then S.sound:Destroy() end
	if S.route then S.route:Destroy() end
	if S.scene then S.scene:Destroy() end
	if S.grid then S.grid:Destroy() end
	if S.gui then S.gui:Destroy() end
	S = nil
end

function Editor.isOpen()
	return S ~= nil
end

-- Donde estabas: para reabrir el editor en el mismo sitio tras probar.
function Editor.view()
	if not S then
		return nil
	end
	return {
		cam = deepCopy(S.cam),
		mode = S.mode,
		step = S.step,
		layer = S.layer,
		yaw = S.yaw,
		color = S.color,
		material = S.material,
		pieceId = S.piece and S.piece.id or nil,
		category = S.category,
		showScenery = S.showScenery,
		clipboard = S.clipboard,
		time = S.time,
	}
end

-- Que datos tiene ahora mismo (para probar sin cerrar).
function Editor.currentData()
	return S and collectData() or nil
end

return Editor
