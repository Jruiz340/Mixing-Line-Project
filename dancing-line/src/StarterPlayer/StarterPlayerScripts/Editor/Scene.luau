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
		local model, corners, _segments, times, speed = PathBuilder.build(folder, level)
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

Scene.buildRoute = buildRoute
Scene.rebuildScene = rebuildScene
Scene.refreshJudgeMarks = refreshJudgeMarks
Scene.markJudged = markJudged
Scene.GRID_LINES = GRID_LINES
Scene.buildGrid = buildGrid
Scene.updateGrid = updateGrid

return Scene
