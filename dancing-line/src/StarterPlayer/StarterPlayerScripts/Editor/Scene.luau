--[[
	Scene
	Lo que se ve en el mundo: la ruta del nivel (con su paisaje, guia,
	diamantes y etiquetas de tiempo), el escenario que se edita, la rejilla
	de la capa y el marcador de la linea.

	Parte del editor (ver Editor/init.luau).
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local PathBuilder = require(Modules:WaitForChild("PathBuilder"))
local World = require(Modules:WaitForChild("World"))
local Theme = require(Modules:WaitForChild("Theme"))
local Scenery = require(Modules:WaitForChild("Scenery"))
local LevelData = require(Modules:WaitForChild("LevelData"))
local Track = require(Modules:WaitForChild("Track"))
local Config = require(Modules:WaitForChild("Config"))
local UI = require(script.Parent.Parent:WaitForChild("UI"))

local Common = require(script.Parent:WaitForChild("Common"))
local snap = Common.snap

local Scene = {}

-- El estado del editor abierto (nil si esta cerrado); lo pone init.
local S = nil
function Scene.bind(state)
	S = state
end

----------------------------------------------------------------------
-- Escena: ruta, piezas, rejilla, fantasma
----------------------------------------------------------------------

--[[
	DONDE EMPIEZA Y DONDE ACABA EL NIVEL.

	La ruta siempre tuvo un principio (el origen) y un final (la ultima
	esquina mas la cola), pero no se veian: en un nivel largo, o en mapa
	libre (donde la cinta es apenas una guia), habia que adivinar hasta
	donde hay que construir. Estas dos marcas lo dicen, con su segundo, y
	solo existen dentro del editor.

	La de META es ademas donde va el final del nivel (el tunel, la puerta o
	lo que pongas): el arco marca el hueco por el que sale la linea.
]]
local START_COLOR = Color3.fromRGB(120, 230, 160)
local END_COLOR = Color3.fromRGB(255, 196, 92)

local function endLabel(parent, text, color, at, height)
	local anchor = Instance.new("Part")
	anchor.Name = "Label"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(1, 1, 1)
	anchor.Position = at + Vector3.new(0, height, 0)
	anchor.Parent = parent
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.new(0, 120, 0, 24)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 1200
	billboard.Parent = anchor
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, 0, 1, 0)
	label.Font = Enum.Font.GothamBlack
	label.TextSize = 14
	label.TextColor3 = color
	label.TextStrokeTransparency = 0.3
	label.Text = text
	label.Parent = billboard
end

local function endPlate(parent, name, color, at, size)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = color
	part.Transparency = 0.35
	part.Size = size
	part.Position = at
	part.Parent = parent
	return part
end

local function buildEnds(folder, corners, times, speed, level, surface)
	local width = Config.pathWidth
	local spins = level.spins

	-- INICIO: donde arranca la linea, siempre en el origen.
	local startAt = Vector3.new(0, surface + 0.1, 0)
	endPlate(folder, "StartMark", START_COLOR, startAt, Vector3.new(width + 2, 0.2, width + 2))
	-- Una flecha corta hacia donde sale la linea.
	local firstDir = World.directionFor(1, spins)
	local alongX = math.abs(firstDir.X) > 0.5
	endPlate(folder, "StartArrow", START_COLOR,
		startAt + firstDir * (width * 0.9),
		alongX and Vector3.new(width, 0.2, 1.2) or Vector3.new(1.2, 0.2, width))
	endLabel(folder, "INICIO", START_COLOR, startAt, 4)

	-- META: la ultima esquina mas la cola, que es donde de verdad se acaba.
	local last = corners[#corners] or Vector3.new(0, 0, 0)
	local lastDir = World.directionFor(#times + 1, spins)
	local finishAt = last + lastDir * (speed * World.TAIL_SECONDS)
	local at = Vector3.new(finishAt.X, surface + 0.1, finishAt.Z)
	endPlate(folder, "EndMark", END_COLOR, at, Vector3.new(width + 2, 0.2, width + 2))
	--[[
		El arco de la meta: dos postes y un dintel, del ancho del camino.
		Marca el hueco por el que sale la linea, que es donde encaja el
		final del nivel (el tunel).
	]]
	-- Lo ancho del arco cruza la direccion en la que SALE la linea, que no
	-- tiene por que ser la del primer tramo.
	local endAlongX = math.abs(lastDir.X) > 0.5
	local across = endAlongX and Vector3.new(0, 0, 1) or Vector3.new(1, 0, 0)
	local half = (width + 2) / 2
	local tall = 14
	for side = -1, 1, 2 do
		endPlate(folder, "EndPost", END_COLOR,
			at + across * (half * side) + Vector3.new(0, tall / 2, 0),
			Vector3.new(0.6, tall, 0.6))
	end
	endPlate(folder, "EndBeam", END_COLOR, at + Vector3.new(0, tall, 0),
		endAlongX and Vector3.new(0.6, 0.6, width + 2.6) or Vector3.new(width + 2.6, 0.6, 0.6))
	local total = (times[#times] or 0) + World.TAIL_SECONDS
	endLabel(folder, string.format("META · %.1f s", total), END_COLOR, at, tall + 3)
end

--[[
	VER LOS CRUCES (botón "Cruces").

	Desde que el lado del giro lo decide el suelo (World.turnInto), un nivel
	puede tener rutas de verdad: tocas pronto y te vas por un ramal, tocas
	tarde y por otro. Pero eso había que construirlo a ciegas, porque nada en
	el editor decía dónde la línea puede doblar ni hacia dónde iría.

	Esto lo dice. Va recorriendo el camino de metro en metro y en cada punto
	hace la MISMA pregunta que hará el juego si el jugador toca ahí, y pinta
	la respuesta:

	  cian      tocando aquí dobla hacia el lado que marcaste: la ruta normal
	  magenta   tocando aquí dobla hacia el OTRO lado, porque es donde hay
	            suelo: ahí tienes una ruta alternativa (o una trampa)
	  rojo      tocando aquí se muere: no hay suelo a ninguno de los dos lados

	Leído de corrido, el camino queda marcado con las VENTANAS en las que se
	puede doblar, que es exactamente lo que significa "semi libertad": no es
	que puedas ir a cualquier parte, es que hay varios momentos válidos y cada
	uno te lleva a un sitio distinto.
]]
local FORK_STEP = 6
local FORK_SAME = Color3.fromRGB(110, 232, 255)
local FORK_OTHER = Color3.fromRGB(255, 120, 235)
local FORK_DEAD = Color3.fromRGB(255, 86, 96)

local function forkMark(parent, at, dir, color, dead)
	local part = Instance.new("Part")
	part.Name = dead and "ForkDead" or "Fork"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = color
	part.Transparency = 0.25
	if dead then
		-- Un punto, no una flecha: no lleva a ningun lado.
		part.Size = Vector3.new(0.9, 0.18, 0.9)
		part.CFrame = CFrame.new(at)
	else
		-- Una marca tumbada hacia donde saldría la línea.
		local alongX = math.abs(dir.X) > 0.5
		part.Size = alongX and Vector3.new(3.2, 0.18, 0.9) or Vector3.new(0.9, 0.18, 3.2)
		part.CFrame = CFrame.new(at + dir * 2.4)
	end
	part.Parent = parent
	return part
end

local function drawForks(folder, world, level, times, speed, surface)
	local spins = level.spins
	local dirs = World.directions(#times + 1, spins)
	local corners = World.corners(times, speed, spins)
	local y = surface + 0.5
	local libres, ramales, muertos = 0, 0, 0

	for i = 1, #times + 1 do
		local from = corners[i - 1]
		local t0 = (i > 1) and times[i - 1] or 0
		-- El último tramo es la cola: dura lo que dure y no acaba en esquina.
		local length = (i <= #times)
			and (corners[i] - from).Magnitude
			or speed * World.TAIL_SECONDS
		local dir = dirs[i]
		for d = FORK_STEP, length - 0.5, FORK_STEP do
			local at = from + dir * d
			local t = t0 + d / speed
			local alto = World.baseYAt(world.jumps, t)
			-- Lo mismo que preguntará el juego si el jugador toca aquí.
			local sigue = World.turnInto(world.rects, at, dir, spins, i, alto)
			local sonda = at + sigue * World.LOOK
			local hay = World.standing(world.rects, sonda.X, sonda.Z, alto)
			local mark = Vector3.new(at.X, y, at.Z)
			if not hay then
				muertos += 1
				forkMark(folder, mark, sigue, FORK_DEAD, true)
			elseif (sigue - dirs[i + 1]).Magnitude < 0.01 then
				libres += 1
				forkMark(folder, mark, sigue, FORK_SAME)
			else
				ramales += 1
				forkMark(folder, mark, sigue, FORK_OTHER)
			end
		end
	end

	if S.onForksCounted then
		S.onForksCounted(libres, ramales, muertos)
	end
end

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
		--[[
			El `true` es "dibuja la cinta aunque sea mapa libre". Dentro del
			editor el camino SIEMPRE se ve: es el plano de trabajo, lo que
			dice por donde va a pasar la linea y en que segundo. Lo que no lo
			ve es el jugador (ver PathBuilder.build).
		]]
		local model, corners, _segments, times, speed = PathBuilder.build(folder, level, true)
		model.Name = "Path"
		local world = World.of(level, times, speed, S.id)
		local theme = Theme.get(level)
		S.theme = theme
		-- La linea de tiempo necesita saber donde esta la linea en cada segundo.
		S.level = level
		S.track = Track.of(times, speed, level.spins)
		S.corners = corners
		S.times = times
		S.speed = speed
		-- Hasta donde llega la ruta; la linea de tiempo dura lo que sea mas
		-- largo, la ruta o la cancion (ver Timeline.refreshDuration): un
		-- nivel recien creado tiene la ruta corta y hay que poder escuchar
		-- y marcar la cancion entera.
		S.routeDuration = (times[#times] or 0) + World.TAIL_SECONDS
		S.duration = math.max(S.routeDuration, S.sound and S.sound.TimeLength or 0)
		S.field = World.isField(level)
		S.surface = S.field and PathBuilder.FIELD_ROUTE_HEIGHT or 0
		--[[
			MAPA LIBRE SIN SUELO EN EL ARRANQUE. La linea sale del origen: si
			ahi no hay nada marcado "Suelo", el nivel mata en el segundo 0 y
			parece un fallo del juego, no un nivel a medias. Se anota aqui,
			donde el mundo ya esta calculado, y lo cuentan el panel de Camino
			y el aviso al probar.
		]]
		S.startHasFloor = (not World.isFreeform(level)) or World.contains(world.rects, 0, 0)
		if S.showScenery then
			local scenery = Scenery.build(folder, level, world, theme, times)
			scenery.Name = "BaseScenery"
		end
		local surface = World.isField(level) and PathBuilder.FIELD_ROUTE_HEIGHT or 0

		--[[
			AYUDAS de la ruta: las flechas de giro, los diamantes y las
			etiquetas con el segundo de cada esquina. Son utiles para
			repasar, pero mientras se construye se plantan encima del nivel
			y no se pueden quitar (son parte de la ruta, no piezas). Por eso
			ahora vienen APAGADAS y se encienden con el boton "Ayudas".
		]]
		if S.showGuides then
			PathBuilder.buildGuide(folder, corners, theme, surface)
			PathBuilder.buildDiamonds(folder, world.diamonds, theme, surface)
		end

		-- Donde empieza y donde acaba: esto no se apaga, es la forma del
		-- nivel (ver buildEnds).
		buildEnds(folder, corners, times, speed, level, surface)

		-- Donde se puede doblar y hacia donde (boton "Cruces", ver drawForks).
		if S.showForks then
			drawForks(folder, world, level, times, speed, surface)
		end

		--[[
			Zonas del nivel: el camino partido en franjas de color cada 10%
			de la cancion, para saber de un vistazo por donde va el 30% o el
			70% cuando se colocan cosas.
		]]
		if S.showZones then
			local total = times[#times] or 0
			local track = Track.of(times, speed, level.spins)
			for zone = 0, 9 do
				local at = total * ((zone + 0.5) / 10)
				local pos = Track.positionAt(track, at)
				local mark = Instance.new("Part")
				mark.Name = "Zone" .. zone
				mark.Anchored = true
				mark.CanCollide = false
				mark.CastShadow = false
				mark.Size = Vector3.new(Config.pathWidth + 2, 0.08, Config.pathWidth + 2)
				mark.Position = Vector3.new(pos.X, surface + 0.06, pos.Z)
				mark.Material = Enum.Material.Neon
				mark.Transparency = 0.35
				mark.Color = Color3.fromHSV(zone / 10, 0.65, 1)
				mark.Parent = folder
				local tag = Instance.new("BillboardGui")
				tag.Size = UDim2.new(0, 44, 0, 18)
				tag.StudsOffset = Vector3.new(0, 2, 0)
				tag.AlwaysOnTop = true
				tag.MaxDistance = 400
				tag.Parent = mark
				local label = Instance.new("TextLabel")
				label.BackgroundTransparency = 1
				label.Size = UDim2.new(1, 0, 1, 0)
				label.Font = Enum.Font.GothamBold
				label.TextSize = 12
				label.TextColor3 = mark.Color
				label.TextStrokeTransparency = 0.4
				label.Text = tostring(zone * 10) .. "%"
				label.Parent = tag
			end
		end

		-- Etiquetas de tiempo en cada esquina (solo con las ayudas puestas).
		for i, corner in ipairs(S.showGuides and corners or {}) do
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
		--[[
			Theme.apply deja la niebla DEL JUEGO (densa, para la camara
			pegada a la linea). En el editor, que mira desde lejos, eso lo
			vuelve todo blanco. Antes se corregia en algunos sitios y en
			otros no, asi que segun por donde se reconstruyera la ruta el
			mundo se quedaba blanco. Ahora se corrige AQUI, que es por donde
			pasan todos.
		]]
		if S.applyFog then
			S.applyFog()
		end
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

--[[
	SE VE LO QUE MATA Y LO QUE SE PISA.

	"Sólido" y "Suelo" son atributos: no se notan mirando la pieza, así que
	no había forma de saber si una quedó marcada (ni de ver que lo estaba
	la que no debía). Ahora las sólidas llevan un borde rojo y las de suelo
	uno verde, solo dentro del editor. Es la herramienta diciendo en qué
	estado está cada cosa, que es su trabajo.
]]
local MARK_SOLID = Color3.fromRGB(255, 86, 96)
local MARK_FLOOR = Color3.fromRGB(104, 224, 150)

local function markJudged(part)
	local old = part:FindFirstChild("JudgeMark")
	if old then
		old:Destroy()
	end
	local solid = part:GetAttribute("Solid") == true
	local floor = part:GetAttribute("Floor") == true
	if not solid and not floor then
		return
	end
	local box = Instance.new("SelectionBox")
	box.Name = "JudgeMark"
	box.Adornee = part
	box.LineThickness = 0.05
	box.Color3 = solid and MARK_SOLID or MARK_FLOOR
	box.SurfaceTransparency = 0.88
	box.SurfaceColor3 = box.Color3
	box.Parent = part
end

-- Repasa toda la escena (tras reconstruirla o tras marcar algo).
local function refreshJudgeMarks()
	if not S.scene then
		return
	end
	for _, d in ipairs(S.scene:GetDescendants()) do
		if d:IsA("BasePart") then
			markJudged(d)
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
	refreshJudgeMarks()
end

--[[
	EL CURSOR DE CONSTRUIR.

	Antes el cursor era una rejilla de 26 lineas de neon y un plano
	translucido que te seguian a todas partes. Funcionaba, pero tapaba justo
	lo que estabas mirando y no contestaba la unica pregunta que importa:
	"¿donde va a caer esto, y a que altura?".

	Ahora, como en Theme Park Tycoon 2, el cursor es la pieza misma:
	  - La HUELLA: el contorno exacto de lo que vas a colocar, girado como
	    lo vas a colocar y pegado a la rejilla. No una celda generica: si la
	    pieza mide 84 studs, el contorno mide 84.
	  - El PALO: una barra fina desde la huella hasta el suelo. Es lo que
	    deja leer la altura; sin el, una pieza en el aire parece estar en el
	    suelo desde cualquier angulo.
	La rejilla de antes sigue estando, pero apagada, en el boton "Rejilla".
]]
local CURSOR_COLOR = Color3.fromRGB(130, 240, 255)
local CURSOR_THICK = 0.14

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

	-- La huella: cuatro barras finas que dibujan el contorno de la pieza.
	S.cellParts = {}
	for i = 1, 4 do
		local bar = Instance.new("Part")
		bar.Name = "Cell" .. i
		bar.Anchored = true
		bar.CanCollide = false
		bar.CanQuery = false
		bar.CastShadow = false
		bar.Material = Enum.Material.Neon
		bar.Color = CURSOR_COLOR
		bar.Transparency = 1
		bar.Parent = folder
		S.cellParts[i] = bar
	end
	-- El palo: de la huella al suelo, para leer la altura.
	local post = Instance.new("Part")
	post.Name = "CellPost"
	post.Anchored = true
	post.CanCollide = false
	post.CanQuery = false
	post.CastShadow = false
	post.Material = Enum.Material.Neon
	post.Color = CURSOR_COLOR
	post.Transparency = 1
	post.Size = Vector3.new(CURSOR_THICK, 1, CURSOR_THICK)
	post.Parent = folder
	S.cellPost = post
end

-- La rejilla de antes: ahora solo si la pides (boton "Rejilla").
local function updateGrid(center)
	local on = S.showPlane == true and center ~= nil
	if not on then
		if S.gridPlane and S.gridPlane.Transparency < 1 then
			S.gridPlane.Transparency = 1
			for _, line in ipairs(S.gridParts) do
				line.Transparency = 1
			end
		end
		return
	end
	local step = S.step
	local span = (GRID_LINES - 1) * step
	local cx, cz = snap(center.X, step), snap(center.Z, step)
	local y = S.layer + 0.03
	for i = 1, GRID_LINES do
		local offset = (i - (GRID_LINES + 1) / 2) * step
		local a = S.gridParts[i]
		a.Transparency = 0.7
		a.Size = Vector3.new(span, 0.06, 0.06)
		a.CFrame = CFrame.new(cx, y, cz + offset)
		local b = S.gridParts[GRID_LINES + i]
		b.Transparency = 0.7
		b.Size = Vector3.new(0.06, 0.06, span)
		b.CFrame = CFrame.new(cx + offset, y, cz)
	end
	S.gridPlane.Transparency = 0.92
	S.gridPlane.Size = Vector3.new(span, 0.05, span)
	S.gridPlane.CFrame = CFrame.new(cx, S.layer + 0.01, cz)
end

--[[
	La huella y el palo. `base` es donde se va a apoyar la pieza (lo que
	devuelve Actions.baseAt: la cara de debajo del raton, o el plano de la
	capa) y `footprint` lo que mide. Sin pieza elegida no hay huella: no
	habria nada que contornear.
]]
local function updateCursor(base, footprint, yaw)
	local bars, post = S.cellParts, S.cellPost
	if not bars or not post then
		return
	end
	if not base or not footprint then
		for _, bar in ipairs(bars) do
			bar.Transparency = 1
		end
		post.Transparency = 1
		return
	end
	local step = S.step
	local cx, cz = snap(base.X, step), snap(base.Z, step)
	local y = base.Y + 0.06
	local cf = CFrame.new(cx, y, cz) * CFrame.Angles(0, math.rad(yaw or 0), 0)
	local w = math.max(footprint.X, CURSOR_THICK * 2)
	local d = math.max(footprint.Z, CURSOR_THICK * 2)
	local t = CURSOR_THICK
	local long = { Vector3.new(w + t, t, t), Vector3.new(w + t, t, t), Vector3.new(t, t, d + t), Vector3.new(t, t, d + t) }
	local where = { Vector3.new(0, 0, d / 2), Vector3.new(0, 0, -d / 2), Vector3.new(w / 2, 0, 0), Vector3.new(-w / 2, 0, 0) }
	for i = 1, 4 do
		bars[i].Transparency = 0.1
		bars[i].Size = long[i]
		bars[i].CFrame = cf * CFrame.new(where[i])
	end
	--[[
		El palo solo aparece cuando la pieza esta en el aire. Pegada al
		suelo no diria nada y seria una barra mas tapando la vista.
	]]
	local tall = base.Y
	if tall > 0.5 then
		post.Transparency = 0.45
		post.Size = Vector3.new(t, tall, t)
		post.CFrame = CFrame.new(cx, tall / 2, cz)
	else
		post.Transparency = 1
	end
end

Scene.buildRoute = buildRoute
Scene.rebuildScene = rebuildScene
Scene.refreshJudgeMarks = refreshJudgeMarks
Scene.markJudged = markJudged
Scene.GRID_LINES = GRID_LINES
Scene.buildGrid = buildGrid
Scene.updateGrid = updateGrid
Scene.updateCursor = updateCursor

return Scene
