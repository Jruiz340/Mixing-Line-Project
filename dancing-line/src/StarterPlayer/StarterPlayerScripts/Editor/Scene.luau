--[[
	Scene
	Lo que se ve en el mundo mientras se edita: el escenario que se
	construye (con sus marcadores etiquetados), la luz del nivel, la rejilla
	y el cursor de construir.

	(Antes aquí se dibujaba la RUTA del nivel —el camino, sus flechas, sus
	zonas, los cruces— porque un nivel era una lista de segundos de giro. Ya
	no hay ruta: un nivel es lo que se construye. Ver Run y el README, "EL
	MODELO NUEVO".)

	Parte del editor (ver Editor/init.luau).
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Theme = require(Modules:WaitForChild("Theme"))
local LevelData = require(Modules:WaitForChild("LevelData"))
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

-- Lo que dura la línea de tiempo sin canción ni prueba: lo bastante para
-- poder colocar cosas en el tiempo antes de tener nada.
Scene.MIN_DURATION = 30

--[[
	EL NIVEL: su tema (cielo, niebla, luz y colores de la interfaz) y lo que
	dura la línea de tiempo. Se llama al abrir y cada vez que cambia algo del
	nivel entero (el tempo, deshacer...).

	La línea de tiempo dura lo más largo de: la canción, la última prueba
	("Probar aquí") y MIN_DURATION. Ya no hay ruta que diga cuánto dura el
	nivel: lo dice la canción, o hasta dónde llegaste probando.
]]
local function buildLevel()
	local level = LevelData.toLevel(S.data, S.id)
	S.level = level
	local theme = Theme.get(level)
	S.theme = theme
	local song = S.sound and S.sound.TimeLength or 0
	local run = S.lastRun and S.lastRun.duration or 0
	S.duration = math.max(song, run, Scene.MIN_DURATION)
	Theme.apply(theme)
	--[[
		Theme.apply deja la niebla DEL JUEGO (densa, para la cámara pegada a
		la línea). En el editor, que mira desde lejos, eso lo vuelve todo
		blanco: se corrige AQUÍ, que es por donde pasan todos.
	]]
	if S.applyFog then
		S.applyFog()
	end
	UI.setTheme(theme)
end

--[[
	SE VE LO QUE MATA, LO QUE SE PISA Y QUÉ ES CADA MARCADOR.

	"Sólido" y "Suelo" son atributos: no se notan mirando la pieza. Las
	sólidas llevan un borde rojo y las de suelo uno verde.

	Los MARCADORES (la salida, la meta, los triggers) son instrucciones y no
	decorado: en el juego no se ven. En el editor llevan una etiqueta con lo
	que hacen, y la salida una flecha hacia donde sale la línea (que es lo
	primero que confunde al colocarla: sale hacia su cara frontal).

	Nada de esto se guarda: son adornos (SelectionBox, BillboardGui y
	HandleAdornments, no partes), y al guardar solo se leen las partes.
]]
local MARK_SOLID = Color3.fromRGB(255, 86, 96)
local MARK_FLOOR = Color3.fromRGB(104, 224, 150)
local LABEL_START = Color3.fromRGB(120, 230, 160)
local LABEL_FINISH = Color3.fromRGB(255, 196, 92)
local LABEL_TRIGGER = Color3.fromRGB(150, 205, 255)

-- Qué dice la etiqueta de un marcador, y de qué color (nil: no lleva).
local function labelFor(part)
	if part:GetAttribute("Start") == true then
		return "INICIO", LABEL_START
	elseif part:GetAttribute("Finish") == true then
		return "META", LABEL_FINISH
	end
	local side = part:GetAttribute("TurnHere")
	if side ~= nil then
		return ((tonumber(side) or 1) < 0 and "GIRO  ↰ izquierda" or "GIRO  ↱ derecha") .. "  ·  toca dentro", LABEL_TRIGGER
	end
	side = part:GetAttribute("TurnWhen")
	if side ~= nil then
		local at = tonumber(part:GetAttribute("At")) or 0
		local span = tonumber(part:GetAttribute("Duration")) or 0.5
		return string.format("%s  ·  toca de %.2f a %.2f s", (tonumber(side) or 1) < 0 and "GIRO  ↰ izquierda" or "GIRO  ↱ derecha",
			at, at + span), LABEL_TRIGGER
	end
	local speed = part:GetAttribute("SpeedHere")
	if speed ~= nil then
		return string.format("VELOCIDAD  %s", tostring(speed)), LABEL_TRIGGER
	end
	speed = part:GetAttribute("SpeedWhen")
	if speed ~= nil then
		return string.format("VELOCIDAD  %s  ·  en %.2f s", tostring(speed), tonumber(part:GetAttribute("At")) or 0), LABEL_TRIGGER
	end
	if part:GetAttribute("Jump") == true then
		return string.format("IMPULSO  ↑ %s", tostring(part:GetAttribute("Rise") or part:GetAttribute("Height") or 14)), LABEL_TRIGGER
	end
	return nil
end

local function clearAdorns(part)
	for _, child in ipairs(part:GetChildren()) do
		if child.Name == "JudgeMark" or child.Name == "EditorLabel" or child.Name == "EditorArrow" then
			child:Destroy()
		end
	end
end

-- Una flecha plana sobre la pieza, hacia su cara frontal (-Z local).
local function arrowOn(part, color)
	local h = part.Size.Y / 2 + 0.15
	local function bar(cf, size)
		local box = Instance.new("BoxHandleAdornment")
		box.Name = "EditorArrow"
		box.Adornee = part
		box.CFrame = cf
		box.Size = size
		box.Color3 = color
		box.Transparency = 0.05
		box.AlwaysOnTop = false
		box.ZIndex = 1
		box.Parent = part
	end
	local length = math.max(part.Size.Z, 3)
	bar(CFrame.new(0, h, -length / 4), Vector3.new(0.35, 0.12, length / 2 + 0.5))
	for _, k in ipairs({ -1, 1 }) do
		bar(CFrame.new(0, h, -length / 2) * CFrame.Angles(0, math.rad(k * 45), 0) * CFrame.new(0, 0, 0.7),
			Vector3.new(0.35, 0.12, 1.4))
	end
end

local function markJudged(part)
	local solid = part:GetAttribute("Solid") == true
	local floor = part:GetAttribute("Floor") == true
	local text, color = labelFor(part)
	--[[
		Se repasa la escena entera tras cada cambio (ver Timeline.poseScene):
		una pieza cuyo adorno ya dice lo que toca no se vuelve a adornar. La
		firma va en un atributo del editor (no viaja al nivel: LevelData solo
		copia los de Stage). Con etiqueta lleva el tamano: la etiqueta y la
		flecha de la salida dependen de el.
	]]
	local sig = string.format("%s%s|%s", solid and "s" or "", floor and "f" or "", text or "")
	if text then
		sig ..= tostring(part.Size)
	end
	if part:GetAttribute("EditorMark") == sig then
		return
	end
	part:SetAttribute("EditorMark", sig)
	clearAdorns(part)
	if solid or floor then
		local box = Instance.new("SelectionBox")
		box.Name = "JudgeMark"
		box.Adornee = part
		box.LineThickness = 0.05
		box.Color3 = solid and MARK_SOLID or MARK_FLOOR
		box.SurfaceTransparency = 0.88
		box.SurfaceColor3 = box.Color3
		box.Parent = part
	end

	if text then
		local billboard = Instance.new("BillboardGui")
		billboard.Name = "EditorLabel"
		billboard.Size = UDim2.new(0, 260, 0, 22)
		billboard.StudsOffset = Vector3.new(0, part.Size.Y / 2 + 2, 0)
		billboard.AlwaysOnTop = true
		billboard.MaxDistance = 600
		billboard.Parent = part
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Size = UDim2.new(1, 0, 1, 0)
		label.Font = Enum.Font.GothamBlack
		label.TextSize = 13
		label.TextColor3 = color
		label.TextStrokeTransparency = 0.3
		label.Text = text
		label.Parent = billboard
		if part:GetAttribute("Start") == true then
			arrowOn(part, color)
		end
	end
end

-- Repasa toda la escena (tras reconstruirla o tras cambiar algo).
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

Scene.buildLevel = buildLevel
Scene.rebuildScene = rebuildScene
Scene.refreshJudgeMarks = refreshJudgeMarks
Scene.markJudged = markJudged
Scene.GRID_LINES = GRID_LINES
Scene.buildGrid = buildGrid
Scene.updateGrid = updateGrid
Scene.updateCursor = updateCursor

return Scene
